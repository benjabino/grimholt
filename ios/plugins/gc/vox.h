// The party's voices. One Apple voice unit takes the microphone and plays your friends.
// 0 = off. 1 = you hear the party, the microphone stays shut. 2 = you hear and talk.
// Nothing is recorded, and nothing goes anywhere but to the others in the party.
#pragma once
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <AudioToolbox/AudioToolbox.h>
#include <os/lock.h>
#include <atomic>
#include "voice_core.h"

@interface GrimVox : NSObject
@property(nonatomic) int want;  // what the player asked for
@property(nonatomic) int is;    // what is really running
@property(nonatomic) BOOL mic;
@property(nonatomic) uint32_t mine;
@property(nonatomic, copy) NSSet<NSNumber *> *hush;
@property(nonatomic, copy) void (^send)(NSData *);
@property(nonatomic, copy) NSString *why;
@property(nonatomic, copy) NSString *was;
@property(nonatomic) NSInteger tries; // so the same trouble twice is still news
@property(nonatomic) int turn;
- (void)want:(int)mode mic:(BOOL)mic who:(uint32_t)who hush:(NSArray *)h;
- (void)hear:(NSData *)d;
- (void)tell;
@end

@implementation GrimVox {
@public
	os_unfair_lock lock;
	grim::Seat *seats;
	AudioUnit unit;
	BOOL plain;                 // the simple unit, for a phone whose voice unit will not answer
	BOOL borrowed, alive;
	AVAudioSessionCategory catWas;
	AVAudioSessionMode modeWas;
	AVAudioSessionCategoryOptions optWas;
	// from the microphone's thread to ours: one writes, one reads
	int16_t ring[32768];
	std::atomic<uint32_t> wr, rd;
	std::atomic<int> ins, outs, loud, played; // how often each side has been called, and the loudest sample in and out since we looked
	int16_t shelf[8192];
	dispatch_queue_t line_;
	dispatch_source_t tick;
	std::atomic<bool> live;     // may the drain send
	grim::Adpcm press;
	grim::Ear ear;
	uint16_t seq;
	double began, spoke, moved, checked;
	int insWas, outsWas, dead, heals, sent, got, level;
	float still;
}

static OSStatus gv_mic(void *me, AudioUnitRenderActionFlags *fl, const AudioTimeStamp *ts, UInt32 bus, UInt32 n, AudioBufferList *) {
	GrimVox *v = (__bridge GrimVox *)me; // nothing in here waits, and nothing is made
	if (n > 8192) return noErr;
	AudioBufferList b;
	b.mNumberBuffers = 1;
	b.mBuffers[0].mNumberChannels = 1;
	b.mBuffers[0].mDataByteSize = n * 2;
	b.mBuffers[0].mData = v->shelf;
	OSStatus e = AudioUnitRender(v->unit, fl, ts, 1, n, &b);
	if (e != noErr) return e;
	uint32_t w = v->wr.load(std::memory_order_relaxed), r = v->rd.load(std::memory_order_acquire);
	int top = 0;
	for (UInt32 i = 0; i < n; i++) {
		int a = abs((int)v->shelf[i]);
		if (a > top) top = a;
		if (w - r < 32768) v->ring[w++ & 32767] = v->shelf[i];
	}
	v->wr.store(w, std::memory_order_release);
	if (top > v->loud.load(std::memory_order_relaxed)) v->loud.store(top, std::memory_order_relaxed);
	v->ins.fetch_add(1, std::memory_order_relaxed);
	return noErr;
}

static OSStatus gv_play(void *me, AudioUnitRenderActionFlags *fl, const AudioTimeStamp *ts, UInt32 bus, UInt32 n, AudioBufferList *out) {
	GrimVox *v = (__bridge GrimVox *)me;
	if (out == NULL || out->mNumberBuffers == 0) return noErr;
	int16_t *p = (int16_t *)out->mBuffers[0].mData;
	float w[1024];
	double now = CACurrentMediaTime();
	for (UInt32 at = 0; at < n; at += 1024) {
		int m = (int)MIN((UInt32)1024, n - at);
		memset(w, 0, sizeof(float) * m);
		if (os_unfair_lock_trylock(&v->lock)) {
			for (int k = 0; k < grim::SEATS; k++) if (v->seats[k].used) v->seats[k].mix(w, m, now);
			os_unfair_lock_unlock(&v->lock);
		}
		int top = 0;
		for (int i = 0; i < m; i++) {
			p[at + i] = grim::soft(w[i]);
			if (abs((int)p[at + i]) > top) top = abs((int)p[at + i]);
		}
		if (top > v->played.load(std::memory_order_relaxed)) v->played.store(top, std::memory_order_relaxed);
	}
	v->outs.fetch_add(1, std::memory_order_relaxed);
	return noErr;
}

- (instancetype)init {
	self = [super init];
	lock = OS_UNFAIR_LOCK_INIT;
	seats = new grim::Seat[grim::SEATS]();
	line_ = dispatch_queue_create("grim.voice", dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INTERACTIVE, 0));
	self.hush = [NSSet set];
	self.why = @"";
	self.was = @"";
	NSNotificationCenter *c = NSNotificationCenter.defaultCenter;
	[c addObserver:self selector:@selector(moved:) name:AVAudioSessionRouteChangeNotification object:nil];
	[c addObserver:self selector:@selector(cut:) name:AVAudioSessionInterruptionNotification object:nil];
	[c addObserver:self selector:@selector(back:) name:UIApplicationDidBecomeActiveNotification object:nil];
	[c addObserver:self selector:@selector(lost:) name:AVAudioSessionMediaServicesWereResetNotification object:nil];
	return self;
}

- (void)dealloc {
	[NSNotificationCenter.defaultCenter removeObserver:self];
	[self shut];
	delete[] seats;
}

// ---------------------------------------------------------------- what the player asks for
- (void)want:(int)mode mic:(BOOL)mic who:(uint32_t)who hush:(NSArray *)h {
	NSMutableSet *q = [NSMutableSet set];
	for (id k in ([h isKindOfClass:NSArray.class] ? h : @[])) if ([k isKindOfClass:NSNumber.class]) [q addObject:@((uint32_t)[k longLongValue])];
	self.hush = q;
	self.mine = who;
	self.mic = mic;
	if (mode == self.want && (mode == 0 || self.is == mode)) return;
	self.want = mode;
	self.why = @"";
	self.tries += 1;
	heals = 0;
	plain = NO;
	int t = ++_turn;
	if (mode < 2) {
		[self open:mode];
		return;
	}
	__weak GrimVox *me = self;
	[AVAudioSession.sharedInstance requestRecordPermission:^(BOOL yes) {
		dispatch_async(dispatch_get_main_queue(), ^{
			GrimVox *v = me;
			if (v == nil || t != v.turn) return;
			if (yes) {
				[v open:2];
				return;
			}
			v.want = 1; // you can still hear them
			v.why = @"The microphone is off for Grimholt. Turn it on in iPhone Settings, under Grimholt.";
			[v open:1];
		});
	}];
}

- (void)open:(int)mode {
	[self shut];
	AVAudioSession *s = AVAudioSession.sharedInstance;
	NSError *e = nil;
	if (mode == 2) {
		if (!borrowed) {
			catWas = s.category;
			modeWas = s.mode;
			optWas = s.categoryOptions;
			borrowed = YES;
		}
		// Apple keeps the game chat mode for itself. This is the one an app may ask for
		AVAudioSessionCategoryOptions o = AVAudioSessionCategoryOptionDefaultToSpeaker | AVAudioSessionCategoryOptionAllowBluetooth | AVAudioSessionCategoryOptionMixWithOthers;
		BOOL ok = [s setCategory:AVAudioSessionCategoryPlayAndRecord mode:AVAudioSessionModeVoiceChat options:o error:&e];
		if (!ok) ok = [s setCategory:AVAudioSessionCategoryPlayAndRecord mode:AVAudioSessionModeDefault options:o error:&e];
		[s setPreferredIOBufferDuration:0.02 error:nil];
		if (!ok || ![s setActive:YES error:&e]) {
			[self trouble:[NSString stringWithFormat:@"the phone would not share its sound, %ld", (long)e.code]];
			return;
		}
	} else if (borrowed) { // give the phone back the way it was, so the game goes on sounding as it did
		borrowed = NO;
		[s setCategory:catWas mode:modeWas options:optWas error:nil];
		[s setActive:YES error:nil];
	}
	if (mode == 0) {
		self.is = 0;
		return;
	}
	OSStatus r = [self build:mode];
	if (r != noErr && mode == 2 && !plain) {
		plain = YES;
		r = [self build:mode];
	}
	if (r != noErr) {
		[self trouble:[NSString stringWithFormat:@"%d", (int)r]];
		return;
	}
	self.is = mode;
	began = checked = CACurrentMediaTime();
	insWas = outsWas = dead = 0;
	still = 0;
	if (mode == 2) [self drain];
}

- (OSStatus)build:(int)mode {
	AudioComponentDescription d = {kAudioUnitType_Output, mode == 2 && !plain ? kAudioUnitSubType_VoiceProcessingIO : kAudioUnitSubType_RemoteIO, kAudioUnitManufacturer_Apple, 0, 0};
	AudioComponent c = AudioComponentFindNext(NULL, &d);
	if (c == NULL) return -1;
	OSStatus e = AudioComponentInstanceNew(c, &unit);
	if (e != noErr) { unit = NULL; return e; }
	UInt32 one = 1, most = 4096, talk = mode == 2;
	AudioStreamBasicDescription f = {grim::RATE, kAudioFormatLinearPCM, kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked, 2, 1, 2, 1, 16, 0};
	AURenderCallbackStruct play = {gv_play, (__bridge void *)self}, hark = {gv_mic, (__bridge void *)self};
	e = AudioUnitSetProperty(unit, kAudioOutputUnitProperty_EnableIO, kAudioUnitScope_Input, 1, &talk, sizeof talk);
	if (e == noErr) e = AudioUnitSetProperty(unit, kAudioOutputUnitProperty_EnableIO, kAudioUnitScope_Output, 0, &one, sizeof one);
	if (e == noErr) e = AudioUnitSetProperty(unit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &f, sizeof f);
	if (e == noErr) e = AudioUnitSetProperty(unit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &play, sizeof play);
	if (e == noErr && talk) e = AudioUnitSetProperty(unit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 1, &f, sizeof f);
	if (e == noErr && talk) e = AudioUnitSetProperty(unit, kAudioOutputUnitProperty_SetInputCallback, kAudioUnitScope_Global, 1, &hark, sizeof hark);
	AudioUnitSetProperty(unit, kAudioUnitProperty_MaximumFramesPerSlice, kAudioUnitScope_Global, 0, &most, sizeof most);
	if (talk && !plain) {
		if (@available(iOS 17.0, *)) { // and it leaves the game as loud as it was
			AUVoiceIOOtherAudioDuckingConfiguration k = {false, kAUVoiceIOOtherAudioDuckingLevelMin};
			AudioUnitSetProperty(unit, kAUVoiceIOProperty_OtherAudioDuckingConfiguration, kAudioUnitScope_Global, 0, &k, sizeof k);
		}
	}
	if (e == noErr) e = AudioUnitInitialize(unit);
	alive = e == noErr;
	if (e == noErr) {
		wr = 0; rd = 0; ins = 0; outs = 0; loud = 0; played = 0;
		e = AudioOutputUnitStart(unit);
	}
	if (e != noErr) [self shut];
	return e;
}

- (void)shut {
	live = false;
	if (tick) {
		dispatch_source_cancel(tick);
		tick = nil;
		dispatch_sync(line_, ^{});
	}
	if (unit) {
		AudioOutputUnitStop(unit);
		if (alive) AudioUnitUninitialize(unit);
		AudioComponentInstanceDispose(unit);
		unit = NULL;
	}
	alive = NO;
	os_unfair_lock_lock(&lock);
	for (int k = 0; k < grim::SEATS; k++) seats[k].clear();
	os_unfair_lock_unlock(&lock);
	level = 0;
}

- (void)trouble:(NSString *)s {
	[self shut];
	self.is = 0;
	self.tries += 1;
	if (heals < 4 && self.want > 0) { // the phone may only be busy. ask again in a moment
		heals++;
		int t = _turn;
		__weak GrimVox *me = self;
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			GrimVox *v = me;
			if (v && t == v.turn && v.want > 0 && v.is == 0) [v open:v.want];
		});
		return;
	}
	self.why = [NSString stringWithFormat:@"Voice chat could not start (%@). Close other calls and try again.", s];
	self.want = 0;
	[self open:0];
}

- (void)again {
	int t = _turn;
	__weak GrimVox *me = self;
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
		GrimVox *v = me;
		if (v && t == v.turn && v.want > 0) [v open:v.want];
	});
}

- (void)moved:(NSNotification *)n { // headphones in, headphones out. Our own changes are not news
	NSUInteger r = [n.userInfo[AVAudioSessionRouteChangeReasonKey] unsignedIntegerValue];
	if (r != AVAudioSessionRouteChangeReasonNewDeviceAvailable && r != AVAudioSessionRouteChangeReasonOldDeviceUnavailable) return;
	dispatch_async(dispatch_get_main_queue(), ^{
		double now = CACurrentMediaTime();
		if (self.is == 0 || now - self->moved < 1.0) return;
		self->moved = now;
		[self again];
	});
}

- (void)cut:(NSNotification *)n { // a phone call
	if ([n.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue] != AVAudioSessionInterruptionTypeEnded) return;
	dispatch_async(dispatch_get_main_queue(), ^{ if (self.want > 0) [self again]; });
}

- (void)back:(NSNotification *)n {
	if (self.want == 0 || unit == NULL) return;
	UInt32 on = 0, z = sizeof on;
	AudioUnitGetProperty(unit, kAudioOutputUnitProperty_IsRunning, kAudioUnitScope_Global, 0, &on, &z);
	if (!on) [self again];
}

- (void)lost:(NSNotification *)n {
	dispatch_async(dispatch_get_main_queue(), ^{ if (self.want > 0) [self again]; });
}

// ---------------------------------------------------------------- your voice, on its way out
- (void)drain {
	press = grim::Adpcm();
	ear = grim::Ear();
	live = true;
	__weak GrimVox *me = self;
	tick = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, line_);
	dispatch_source_set_timer(tick, DISPATCH_TIME_NOW, 20 * NSEC_PER_MSEC, 4 * NSEC_PER_MSEC);
	dispatch_source_set_event_handler(tick, ^{ [me pour]; });
	dispatch_resume(tick);
}

- (void)pour {
	uint32_t r = rd.load(std::memory_order_relaxed), w = wr.load(std::memory_order_acquire);
	while (live && w - r >= grim::FRAME) {
		float f[grim::FRAME];
		for (int i = 0; i < grim::FRAME; i++) f[i] = ring[(r + i) & 32767] / 32768.0f;
		r += grim::FRAME;
		rd.store(r, std::memory_order_release);
		seq++;
		if (!self.mic || !ear.open(f)) continue;
		uint8_t o[grim::NOTE];
		grim::squeeze(f, self.mine, seq, press, o);
		NSData *d = [NSData dataWithBytes:o length:sizeof(o)];
		__weak GrimVox *me = self;
		dispatch_async(dispatch_get_main_queue(), ^{
			GrimVox *v = me;
			if (v == nil || v.is != 2 || !v.mic || v.send == nil) return;
			v->spoke = CACurrentMediaTime();
			v->sent++;
			v.send(d);
		});
	}
}

// ---------------------------------------------------------------- a friend's voice, on its way in
- (void)hear:(NSData *)d {
	uint32_t who = 0;
	uint16_t q = 0;
	float f[grim::FRAME];
	if (!grim::unsqueeze((const uint8_t *)d.bytes, d.length, &who, &q, f)) return;
	if (who == self.mine || [self.hush containsObject:@(who)]) return;
	got++;
	if (self.is == 0) return;
	double now = CACurrentMediaTime();
	os_unfair_lock_lock(&lock);
	int at = -1;
	for (int k = 0; k < grim::SEATS; k++) if (seats[k].used && seats[k].who == who) at = k;
	if (at < 0) {
		double old = 1e18;
		for (int k = 0; k < grim::SEATS; k++) {
			double h = seats[k].used ? seats[k].heard : -1.0;
			if (h < old) { old = h; at = k; }
		}
		seats[at].clear();
	}
	seats[at].who = who;
	seats[at].put(f, q, now);
	seats[at].used = true;
	os_unfair_lock_unlock(&lock);
}

// ---------------------------------------------------------------- is it well
- (void)look {
	double now = CACurrentMediaTime();
	if (self.is == 0 || now - checked < 1.5 || UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return;
	checked = now;
	int a = ins, b = outs;
	BOOL deaf = self.is == 2 && a == insWas, mute = b == outsWas;
	insWas = a;
	outsWas = b;
	dead = deaf || mute ? dead + 1 : 0;
	if (self.is == 2 && loud.load() == 0 && !deaf) still += 1.5f; else still = 0; // a microphone that hears exactly nothing is not listening
	if (dead < 2 && still < 6.0f) return;
	dead = 0;
	still = 0;
	if (heals >= 4) return;
	heals++;
	if (self.is == 2) plain = !plain; // the other unit may do better
	[self open:self.want];
}

- (void)tell { // what the game should draw
	[self look];
	double now = CACurrentMediaTime();
	int top = loud.exchange(0);
	int lv = top < 60 ? 0 : top < 330 ? 1 : top < 1000 ? 2 : top < 3300 ? 3 : top < 10000 ? 4 : 5;
	level = lv > level ? lv : MAX(lv, level - 1);
	NSMutableArray *a = [NSMutableArray array];
	os_unfair_lock_lock(&lock);
	for (int k = 0; k < grim::SEATS; k++) if (seats[k].used && now - seats[k].heard < 0.35) [a addObject:@(seats[k].who)];
	os_unfair_lock_unlock(&lock);
	NSDictionary *o = @{@"is" : @(self.is), @"want" : @(self.want), @"lv" : @(self.is == 2 && self.mic ? level : 0), @"talk" : a, @"out" : @(played.exchange(0) > 200), @"me" : @(self.is == 2 && now - spoke < 0.35), @"sent" : @(sent / 25), @"got" : @(got / 25), @"plain" : @(plain), @"heals" : @(heals), @"try" : @(self.tries), @"why" : self.why ?: @""};
	NSData *j = [NSJSONSerialization dataWithJSONObject:o options:NSJSONWritingSortedKeys error:nil];
	NSString *s = j ? [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding] : @"";
	if ([s isEqualToString:self.was]) return;
	self.was = s;
	setenv("GH_GC_VOX", s.UTF8String, 1);
}

@end
