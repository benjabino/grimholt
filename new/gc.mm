// Game Center for Grimholt. The game and this file pass notes through two
// environment variables: the game writes GH_GC_CMD, this writes GH_GC_OUT.
// A party is two to four phones. It lives on while anyone is left in it, and an
// empty seat can be filled again. Everything happens on the main thread.
#import <Foundation/Foundation.h>
#import <GameKit/GameKit.h>
#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#include <os/lock.h>
#include "vox.h"
#include "cloud_core.h"
#include "store_core.h"
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <arpa/inet.h>

@interface GrimGC : NSObject <GKGameCenterControllerDelegate, GKMatchmakerViewControllerDelegate, GKMatchDelegate, GKLocalPlayerListener>
@property(nonatomic, strong) NSTimer *timer;
@property(nonatomic, strong) UIViewController *signIn;
@property(nonatomic) NSInteger last;
@property(nonatomic) BOOL asked;
@property(nonatomic) BOOL settled;
@property(nonatomic) BOOL listening;
@property(nonatomic) BOOL invited; // this phone tapped someone else's invitation
@property(nonatomic) BOOL started;
@property(nonatomic) BOOL seeking; // two people typed the same four numbers
@property(nonatomic) NSInteger party;
@property(nonatomic, strong) GKMatch *match;
@property(nonatomic, strong) NSMutableData *early; // arrived before the game opened the door
@property(nonatomic, strong) dispatch_source_t door;
@property(nonatomic, strong) dispatch_source_t reader;
@property(nonatomic, strong) dispatch_source_t writer;
@property(nonatomic) BOOL writing;
@property(nonatomic, strong) NSMutableData *toGame;
@property(nonatomic, strong) NSMutableData *fromBuf; // an unfinished note from the game
@property(nonatomic) NSInteger beat;
@property(nonatomic) int srv;
@property(nonatomic) int sock;
@property(nonatomic, strong) GrimVox *vox;
@end

@implementation GrimGC

- (UIViewController *)top {
	UIWindow *found = nil;
	for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
		if (![sc isKindOfClass:UIWindowScene.class]) continue;
		for (UIWindow *w in ((UIWindowScene *)sc).windows) {
			if (w.isKeyWindow || found == nil) found = w;
		}
	}
	if (found == nil) found = UIApplication.sharedApplication.delegate.window;
	UIViewController *c = found.rootViewController;
	while (c.presentedViewController) c = c.presentedViewController;
	return c;
}

- (void)answer:(NSInteger)n with:(NSDictionary *)d {
	dispatch_async(dispatch_get_main_queue(), ^{
		NSMutableDictionary *m = [d mutableCopy];
		m[@"n"] = @(n);
		NSData *j = [NSJSONSerialization dataWithJSONObject:m options:0 error:nil];
		if (j == nil) return;
		NSString *s = [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding];
		setenv("GH_GC_OUT", s.UTF8String, 1);
	});
}

- (void)start {
	if (self.asked) return;
	self.asked = YES;
	__weak GrimGC *me = self;
	GKLocalPlayer.localPlayer.authenticateHandler = ^(UIViewController *vc, NSError *err) {
		// kept until the player asks for it: nothing pops up over a fight
		me.signIn = vc;
		me.settled = YES;
		if (GKLocalPlayer.localPlayer.isAuthenticated && !me.listening) {
			me.listening = YES;
			[GKLocalPlayer.localPlayer registerListener:me]; // invitations from friends
		}
	};
}

// ---------------------------------------------------------------- up to four phones, one party
// Game Center joins the phones. The game itself talks to a private door on this
// phone (127.0.0.1), and everything that goes through it is carried to the other one.
- (void)tellParty:(int)port players:(NSInteger)n {
	self.party += 1;
	NSString *s = [NSString stringWithFormat:@"{\"n\":%ld,\"port\":%d,\"players\":%ld}", (long)self.party, port, (long)n];
	setenv("GH_GC_PARTY", s.UTF8String, 1);
}

// anything Game Center has to say to the player, in its own words
- (void)say:(NSString *)what error:(NSError *)e {
	static NSInteger k = 0;
	k += 1;
	NSMutableDictionary *m = [@{@"n" : @(k), @"say" : what} mutableCopy];
	if (e) m[@"why"] = [NSString stringWithFormat:@"%@ (%@ %ld)", e.localizedDescription ?: @"", [e.domain stringByReplacingOccurrencesOfString:@"ErrorDomain" withString:@""], (long)e.code];
	NSData *j = [NSJSONSerialization dataWithJSONObject:m options:0 error:nil];
	if (j == nil) return;
	setenv("GH_GC_SAY", [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding].UTF8String, 1);
}

- (void)showMaker:(GKMatchmakerViewController *)vc {
	if (vc == nil) return;
	vc.matchmakerDelegate = self;
	vc.modalPresentationStyle = UIModalPresentationFullScreen;
	[[self top] presentViewController:vc animated:YES completion:nil];
}

- (BOOL)party_open {
	GKMatchRequest *r = [GKMatchRequest new];
	r.minPlayers = 2;
	r.maxPlayers = 4;
	r.defaultNumberOfPlayers = 4;
	r.inviteMessage = @"There is a seat at the fire. Come and fight beside me in Grimholt.";
	GKMatchmakerViewController *vc = [[GKMatchmakerViewController alloc] initWithMatchRequest:r];
	if (vc == nil) return NO;
	r.playerGroup = 1000000 + arc4random_uniform(900000000); // a room of its own every time: only the invited can be in it, never a stranger
	self.invited = NO;
	if (self.match && self.started) { // the party is on the road already: this fills the empty seats
		if (self.match.players.count >= 3) return NO;
		[vc addPlayersToMatch:self.match];
	}
	[self showMaker:vc];
	return YES;
}

- (void)player:(GKPlayer *)player didAcceptInvite:(GKInvite *)invite {
	dispatch_async(dispatch_get_main_queue(), ^{
		self.invited = YES;
		GKMatchmakerViewController *vc = [[GKMatchmakerViewController alloc] initWithInvite:invite];
		UIViewController *t = [self top];
		if ([t isKindOfClass:GKMatchmakerViewController.class]) {
			[t dismissViewControllerAnimated:NO completion:^{ [self showMaker:vc]; }];
		} else {
			[self showMaker:vc];
		}
	});
}

- (void)matchmakerViewControllerWasCancelled:(GKMatchmakerViewController *)vc {
	[vc dismissViewControllerAnimated:YES completion:nil];
	[self say:@"cancelled" error:nil];
}

- (void)matchmakerViewController:(GKMatchmakerViewController *)vc didFailWithError:(NSError *)error {
	[vc dismissViewControllerAnimated:YES completion:nil];
	[self say:@"failed" error:error];
}

// no invitation at all: everyone who types the same four numbers is put in the same room
- (void)meet:(NSInteger)code {
	[GKMatchmaker.sharedMatchmaker cancel];
	GKMatchRequest *r = [GKMatchRequest new];
	r.minPlayers = 2;
	r.maxPlayers = 4;
	r.defaultNumberOfPlayers = 2;
	r.playerGroup = 420000 + (NSUInteger)code;
	self.invited = NO;
	self.seeking = YES;
	NSInteger mine = ++self.beat;
	void (^done)(NSError *) = ^(NSError *e) {
		dispatch_async(dispatch_get_main_queue(), ^{
			if (!self.seeking || mine != self.beat) return;
			self.seeking = NO;
			[self say:@"failed" error:e];
		});
	};
	if (self.match && self.started) { // room for one more
		[GKMatchmaker.sharedMatchmaker addPlayersToMatch:self.match matchRequest:r completionHandler:^(NSError *e) {
			if (e) done(e);
			else dispatch_async(dispatch_get_main_queue(), ^{ if (mine == self.beat) self.seeking = NO; });
		}];
		return;
	}
	[GKMatchmaker.sharedMatchmaker findMatchForRequest:r withCompletionHandler:^(GKMatch *m, NSError *e) {
		if (e || m == nil) { done(e); return; }
		dispatch_async(dispatch_get_main_queue(), ^{
			if (!self.seeking) { [m disconnect]; return; }
			self.seeking = NO;
			[self take:m];
		});
	}];
}

- (void)stopMeeting {
	if (!self.seeking) return;
	self.seeking = NO;
	[GKMatchmaker.sharedMatchmaker cancel];
}

- (void)matchmakerViewController:(GKMatchmakerViewController *)vc didFindMatch:(GKMatch *)match {
	[vc dismissViewControllerAnimated:YES completion:nil];
	[self take:match];
}

- (void)take:(GKMatch *)match {
	if (self.match == match && self.started) return; // someone took an empty seat; the road goes on
	[self closeDoor];
	if (self.match && self.match != match) {
		self.match.delegate = nil;
		[self.match disconnect];
	}
	self.early = [NSMutableData data];
	self.started = NO;
	self.match = match;
	match.delegate = self;
	[self maybeStart];
	// a friend who said yes and never arrived does not hold up the others for ever
	NSInteger mine = ++self.beat;
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(14 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
		if (mine == self.beat && self.match == match && !self.started && match.players.count > 0) [self go];
	});
}

- (void)maybeStart {
	if (self.started || self.match == nil || self.match.expectedPlayerCount > 0 || self.match.players.count == 0) return;
	[self go];
}

- (void)go {
	self.started = YES;
	[GKMatchmaker.sharedMatchmaker finishMatchmakingForMatch:self.match];
	[self openDoor];
}

- (void)openDoor {
	int s = socket(AF_INET, SOCK_STREAM, 0);
	if (s < 0) return;
	int one = 1;
	setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &one, sizeof(one));
	struct sockaddr_in a;
	memset(&a, 0, sizeof(a));
	a.sin_len = sizeof(a);
	a.sin_family = AF_INET;
	a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
	a.sin_port = 0;
	socklen_t n = sizeof(a);
	if (bind(s, (struct sockaddr *)&a, sizeof(a)) != 0 || listen(s, 1) != 0 || getsockname(s, (struct sockaddr *)&a, &n) != 0) {
		close(s);
		return;
	}
	fcntl(s, F_SETFL, fcntl(s, F_GETFL, 0) | O_NONBLOCK);
	self.srv = s;
	self.toGame = [NSMutableData data];
	self.fromBuf = [NSMutableData data];
	__weak GrimGC *me = self;
	self.door = dispatch_source_create(DISPATCH_SOURCE_TYPE_READ, s, 0, dispatch_get_main_queue());
	dispatch_source_set_event_handler(self.door, ^{ [me letIn]; });
	dispatch_source_set_cancel_handler(self.door, ^{ close(s); });
	dispatch_resume(self.door);
	[self tellParty:ntohs(a.sin_port) players:(NSInteger)self.match.players.count + 1];
}

- (void)letIn {
	int c = accept(self.srv, NULL, NULL);
	if (c < 0) return;
	if (self.reader) { // one game only
		close(c);
		return;
	}
	int one = 1;
	setsockopt(c, SOL_SOCKET, SO_NOSIGPIPE, &one, sizeof(one));
	setsockopt(c, IPPROTO_TCP, TCP_NODELAY, &one, sizeof(one));
	fcntl(c, F_SETFL, fcntl(c, F_GETFL, 0) | O_NONBLOCK);
	self.sock = c;
	__weak GrimGC *me = self;
	self.reader = dispatch_source_create(DISPATCH_SOURCE_TYPE_READ, c, 0, dispatch_get_main_queue());
	dispatch_source_set_event_handler(self.reader, ^{ [me fromGame]; });
	dispatch_source_set_cancel_handler(self.reader, ^{ close(c); });
	self.writer = dispatch_source_create(DISPATCH_SOURCE_TYPE_WRITE, c, 0, dispatch_get_main_queue());
	dispatch_source_set_event_handler(self.writer, ^{ [me flush]; });
	self.writing = NO; // sleeps until there is something the socket would not take
	dispatch_resume(self.reader);
	[self.toGame appendData:self.early];
	self.early = [NSMutableData data];
	[self flush];
}

- (void)fromGame {
	NSMutableData *d = self.fromBuf;
	char b[16384];
	BOOL gone = NO;
	for (int k = 0; k < 64; k++) {
		ssize_t n = read(self.sock, b, sizeof(b));
		if (n > 0) {
			[d appendBytes:b length:(NSUInteger)n];
			continue;
		}
		if (n == 0 || (errno != EAGAIN && errno != EWOULDBLOCK && errno != EINTR)) gone = YES;
		break;
	}
	// The game writes notes: four bytes of length, one spare byte, then the note. Only whole
	// notes are sent on, so that notes from three friends can never be cut into each other.
	NSUInteger at = 0, from = 0;
	const uint8_t *p = (const uint8_t *)d.bytes;
	NSUInteger len = d.length;
	while (self.match) {
		BOOL whole = NO;
		NSUInteger size = 0;
		if (len - at >= 5) {
			uint32_t n = (uint32_t)p[at] | ((uint32_t)p[at + 1] << 8) | ((uint32_t)p[at + 2] << 16) | ((uint32_t)p[at + 3] << 24);
			if (n > 80000) { gone = YES; break; } // Game Center carries at most 87 KB at a time
			size = 5 + (NSUInteger)n;
			whole = len - at >= size;
		}
		if (at > from && (!whole || at - from + size > 60000)) {
			NSError *e = nil;
			[self.match sendDataToAllPlayers:[d subdataWithRange:NSMakeRange(from, at - from)] withDataMode:GKMatchSendDataReliable error:&e];
			from = at;
		}
		if (!whole) break;
		at += size;
	}
	if (from > 0) [d replaceBytesInRange:NSMakeRange(0, from) withBytes:NULL length:0];
	if (gone) [self hangUp];
}

- (void)flush {
	if (self.reader == nil) return;
	while (self.toGame.length > 0) {
		ssize_t n = write(self.sock, self.toGame.bytes, self.toGame.length);
		if (n > 0) {
			[self.toGame replaceBytesInRange:NSMakeRange(0, (NSUInteger)n) withBytes:NULL length:0];
			continue;
		}
		if (n < 0 && errno == EINTR) continue;
		if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) {
			if (!self.writing) {
				self.writing = YES;
				dispatch_resume(self.writer);
			}
			return;
		}
		[self hangUp];
		return;
	}
	if (self.writing) {
		self.writing = NO;
		dispatch_suspend(self.writer);
	}
}

- (void)closeDoor {
	if (self.writer) {
		dispatch_source_cancel(self.writer);
		if (!self.writing) dispatch_resume(self.writer); // a sleeping source must be woken before it is let go
		self.writer = nil;
		self.writing = NO;
	}
	if (self.reader) {
		dispatch_source_cancel(self.reader);
		self.reader = nil;
	}
	if (self.door) {
		dispatch_source_cancel(self.door);
		self.door = nil;
	}
}

- (void)hangUp {
	[self closeDoor];
	[self.vox want:0 mic:NO who:0 hush:@[]];
	GKMatch *m = self.match;
	self.match = nil;
	m.delegate = nil;
	[m disconnect];
}

- (void)match:(GKMatch *)match didReceiveData:(NSData *)data fromRemotePlayer:(GKPlayer *)player {
	NSData *d = [data copy];
	dispatch_async(dispatch_get_main_queue(), ^{
		if (match != self.match) return;
		if (grim::is_voice((const uint8_t *)d.bytes, d.length)) { // not for the game
			[self.vox hear:d];
			return;
		}
		if (self.reader) {
			[self.toGame appendData:d];
			[self flush];
		} else {
			[self.early appendData:d];
		}
	});
}

- (void)match:(GKMatch *)match player:(GKPlayer *)player didChangeConnectionState:(GKPlayerConnectionState)state {
	dispatch_async(dispatch_get_main_queue(), ^{
		if (match != self.match) return;
		if (state == GKPlayerStateConnected) [self maybeStart];
		else if (state == GKPlayerStateDisconnected) {
			if (!self.started) [self maybeStart];
			else if (match.players.count == 0) [self hangUp]; // the last one turned the light off
		}
	});
}

- (BOOL)match:(GKMatch *)match shouldReinviteDisconnectedPlayer:(GKPlayer *)player {
	return YES;
}

- (void)match:(GKMatch *)match didFailWithError:(NSError *)error {
	dispatch_async(dispatch_get_main_queue(), ^{
		if (match == self.match && match.players.count == 0) [self hangUp];
	});
}

- (void)look {
	[self.vox tell];
	const char *raw = getenv("GH_GC_CMD");
	if (raw == NULL || raw[0] == 0) return;
	NSData *data = [NSData dataWithBytes:raw length:strlen(raw)];
	NSDictionary *q = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
	if (![q isKindOfClass:NSDictionary.class]) return;
	NSInteger n = [q[@"n"] integerValue];
	if (n == self.last) return;
	self.last = n;
	NSString *op = q[@"op"];
	GKLocalPlayer *pl = GKLocalPlayer.localPlayer;
	if ([op isEqualToString:@"state"]) {
		[self start];
		[self answer:n with:@{@"in" : @(pl.isAuthenticated), @"settled" : @(self.settled || pl.isAuthenticated), @"sheet" : @(self.signIn != nil), @"name" : pl.isAuthenticated ? (pl.displayName ?: @"") : @""}];
	} else if ([op isEqualToString:@"login"]) {
		[self start];
		if (self.signIn && !pl.isAuthenticated) {
			UIViewController *vc = self.signIn;
			self.signIn = nil;
			[[self top] presentViewController:vc animated:YES completion:nil];
			[self answer:n with:@{@"shown" : @YES}];
		} else {
			[self answer:n with:@{@"shown" : @NO, @"in" : @(pl.isAuthenticated)}];
		}
	} else if (!pl.isAuthenticated) {
		[self answer:n with:@{@"error" : @"out"}];
	} else if ([op isEqualToString:@"party"]) {
		[self answer:n with:[self party_open] ? @{@"shown" : @YES} : @{@"error" : @"no"}];
	} else if ([op isEqualToString:@"meet"]) {
		[self meet:[q[@"code"] integerValue]];
		[self answer:n with:@{@"shown" : @YES}];
	} else if ([op isEqualToString:@"voice"]) {
		int mode = self.match ? [q[@"mode"] intValue] : 0;
		GKMatchSendDataMode how = [q[@"sure"] boolValue] ? GKMatchSendDataReliable : GKMatchSendDataUnreliable;
		__weak GrimGC *me = self;
		self.vox.send = ^(NSData *d) {
			GKMatch *m = me.match;
			if (m && m.players.count) [m sendDataToAllPlayers:d withDataMode:how error:nil];
		};
		[self.vox want:mode mic:[q[@"mic"] boolValue] who:(uint32_t)[q[@"id"] longLongValue] hush:q[@"hush"]];
		[self answer:n with:@{@"shown" : @YES}];
	} else if ([op isEqualToString:@"unmeet"]) {
		[self stopMeeting];
		[self answer:n with:@{@"shown" : @YES}];
	} else {
		[self answer:n with:@{@"error" : @"op"}];
	}
}

- (void)gameCenterViewControllerDidFinish:(GKGameCenterViewController *)c {
	[c dismissViewControllerAnimated:YES completion:nil];
}

@end

static GrimGC *the_gc = nil;
static GrimCloud *the_ck = nil;
static GrimStore *the_sk = nil;

void grim_gc_init() {
	the_gc = [GrimGC new];
	the_gc.vox = [GrimVox new];
	setenv("GH_GC_HERE", "1", 1);
	GrimGC *g = the_gc;
	g.timer = [NSTimer timerWithTimeInterval:0.15 repeats:YES block:^(NSTimer *t) {
		[g look];
	}];
	[NSRunLoop.mainRunLoop addTimer:g.timer forMode:NSRunLoopCommonModes];
	the_ck = [GrimCloud new];
	GrimCloud *c = the_ck;
	c.timer = [NSTimer timerWithTimeInterval:0.12 repeats:YES block:^(NSTimer *t) {
		[c look];
	}];
	[NSRunLoop.mainRunLoop addTimer:c.timer forMode:NSRunLoopCommonModes];
	the_sk = [GrimStore new];
	GrimStore *s = the_sk;
	s.timer = [NSTimer timerWithTimeInterval:0.2 repeats:YES block:^(NSTimer *t) {
		[s look];
	}];
	[NSRunLoop.mainRunLoop addTimer:s.timer forMode:NSRunLoopCommonModes];
}

void grim_gc_deinit() {
	[the_sk.timer invalidate];
	the_sk = nil;
	[the_ck.timer invalidate];
	the_ck = nil;
	[the_gc.timer invalidate];
	the_gc = nil;
}
