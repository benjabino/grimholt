#if 0
#import "old/gc.mm"
#else
#import "new/gc.mm"
#endif
#import <objc/runtime.h>
#import <AudioToolbox/AudioToolbox.h>
#define VLOG(...) do { fprintf(stderr, "%s\n", [[NSString stringWithFormat:__VA_ARGS__] UTF8String]); fflush(stderr); } while (0)
static int g_start, g_conf, g_sent; static double g_ph; static GrimVox *g_v; static int g_game; static float g_peak;
#if 0
@interface GrimVox (T) @end
@implementation GrimVox (T)
- (void)t_start { g_start++; [self t_start]; }
@end
#endif
static OSStatus tone(void *, AudioUnitRenderActionFlags *, const AudioTimeStamp *, UInt32, UInt32 n, AudioBufferList *b) { // the game's own sound, as Godot plays it
	g_game++; int16_t *p = (int16_t *)b->mBuffers[0].mData; for (UInt32 i = 0; i < n; i++) { g_ph += 440.0 * 2 * M_PI / 44100.0; p[i * 2] = p[i * 2 + 1] = (int16_t)(sin(g_ph) * 300); } return noErr; }
static void game() {
	NSError *e = nil; [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:&e]; [AVAudioSession.sharedInstance setActive:YES error:&e];
	AudioComponentDescription d = {kAudioUnitType_Output, kAudioUnitSubType_RemoteIO, kAudioUnitManufacturer_Apple, 0, 0}; AudioUnit u; AudioComponentInstanceNew(AudioComponentFindNext(NULL, &d), &u);
	AudioStreamBasicDescription f = {44100, kAudioFormatLinearPCM, kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked, 4, 1, 4, 2, 16, 0}; AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &f, sizeof f);
	AURenderCallbackStruct c = {tone, NULL}; AudioUnitSetProperty(u, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &c, sizeof c);
	VLOG(@"VT game sound init %d start %d", (int)AudioUnitInitialize(u), (int)AudioOutputUnitStart(u));
}
@interface D : UIResponder <UIApplicationDelegate> @property(nonatomic, strong) UIWindow *window; @end
@implementation D
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
	self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds]; self.window.rootViewController = [UIViewController new]; [self.window makeKeyAndVisible];
	game();
	[NSNotificationCenter.defaultCenter addObserverForName:AVAudioEngineConfigurationChangeNotification object:nil queue:nil usingBlock:^(NSNotification *n) { g_conf++; }];
	[NSNotificationCenter.defaultCenter addObserverForName:AVAudioSessionRouteChangeNotification object:nil queue:nil usingBlock:^(NSNotification *n) { VLOG(@"VT route change %@", n.userInfo[AVAudioSessionRouteChangeReasonKey]); }];
#if 0
	method_exchangeImplementations(class_getInstanceMethod(GrimVox.class, @selector(start)), class_getInstanceMethod(GrimVox.class, @selector(t_start)));
#endif
	g_v = [GrimVox new]; g_v.send = ^(NSData *d) { g_sent++; };
	__block grim::Adpcm ad; __block uint16_t sq = 0; __block double ph = 0; // a friend who never stops humming
	[NSTimer scheduledTimerWithTimeInterval:0.04 repeats:YES block:^(NSTimer *t) { float f[grim::FRAME]; for (int i = 0; i < grim::FRAME; i++) { ph += 300.0 * 2 * M_PI / 16000.0; f[i] = 0.3f * sinf(ph); } uint8_t o[grim::NOTE]; grim::squeeze(f, 55, ++sq, ad, o); [g_v hear:[NSData dataWithBytes:o length:sizeof o]]; }];
	int plan[][2] = {{2, 1}, {7, 2}, {13, 0}, {16, 2}, {21, 1}};
	for (auto &q : plan) { int at = q[0], m = q[1]; dispatch_after(dispatch_time(DISPATCH_TIME_NOW, at * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ VLOG(@"VT ---- ask for %d", m); [g_v want:m mic:YES who:7 hush:@[]]; }); }
	__block int k = 0; [NSTimer scheduledTimerWithTimeInterval:0.15 repeats:YES block:^(NSTimer *t) { [g_v tell]; if (++k % 7) return; AVAudioSession *s = AVAudioSession.sharedInstance;
		VLOG(@"VT %4.1fs starts %d conf %d sent %d game %d rate %.0f in %@ out %@ mode %@ | %s", k * 0.15, g_start, g_conf, g_sent, g_game, s.sampleRate, s.currentRoute.inputs.firstObject.portType, s.currentRoute.outputs.firstObject.portType, [NSString stringWithFormat:@"%@ %@", [s.category substringFromIndex:22], [s.mode substringFromIndex:18]], getenv("GH_GC_VOX") ?: ""); if (k > 150) { VLOG(@"VT END"); exit(0); } }];
	return YES; }
@end
int main(int c, char **v) { @autoreleasepool { return UIApplicationMain(c, v, nil, @"D"); } }
