#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>
#import <AVFoundation/AVFoundation.h>
#import "PreferencesManager.h"
#import "SpeedBubbleView.h"

static SpeedBubbleView *gSpeedBubble = nil;
static CLLocationManager *gLocationManager = nil;
static AVAudioPlayer *gAudioPlayer = nil;

@interface CPLocationObserver : NSObject <CLLocationManagerDelegate>
@end

@implementation CPLocationObserver
- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    CLLocation *loc = locations.lastObject;
    if (!loc || loc.speed < 0) return;
    NSInteger kmh = (NSInteger)llround(loc.speed * 3.6);
    dispatch_async(dispatch_get_main_queue(), ^{
        [gSpeedBubble updateSpeedKmh:kmh];
    });
}
@end

static CPLocationObserver *gLocationObserver = nil;

static void CPPlayWelcomeSound(void) {
    if (![PreferencesManager shared].welcomeSoundEnabled) return;
    // Tuỳ chỉnh đường dẫn file âm chào MP3/M4A của bạn tại đây
    NSString *soundPath = @"/var/mobile/Media/CarPlayPro/welcome.m4a";
    if (![[NSFileManager defaultManager] fileExistsAtPath:soundPath]) return;

    NSError *err = nil;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback
             withOptions:AVAudioSessionCategoryOptionMixWithOthers
                   error:&err];
    [session setActive:YES error:&err];

    NSURL *url = [NSURL fileURLWithPath:soundPath];
    gAudioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&err];
    if (!err) {
        [gAudioPlayer prepareToPlay];
        [gAudioPlayer play];
    }
}

static void CPAttachSpeedBubbleIfNeeded(UIWindow *window) {
    if (!window || ![PreferencesManager shared].enabled) return;
    if (![PreferencesManager shared].speedBubbleEnabled) {
        [gSpeedBubble removeFromSuperview];
        gSpeedBubble = nil;
        return;
    }

    if (!gSpeedBubble) {
        gSpeedBubble = [[SpeedBubbleView alloc] initWithFrame:CGRectMake(window.bounds.size.width - 92, 20, 72, 72)];
    }
    gSpeedBubble.speedLimit = [PreferencesManager shared].speedLimit;
    if (gSpeedBubble.superview != window) {
        [window addSubview:gSpeedBubble];
    }

    if (!gLocationManager) {
        gLocationObserver = [[CPLocationObserver alloc] init];
        gLocationManager = [[CLLocationManager alloc] init];
        gLocationManager.delegate = gLocationObserver;
        gLocationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation;
        [gLocationManager requestAlwaysAuthorization];
        [gLocationManager startUpdatingLocation];
    }
}

static void CPReloadPrefs(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    [[PreferencesManager shared] reload];
    if (gSpeedBubble) {
        dispatch_async(dispatch_get_main_queue(), ^{
            gSpeedBubble.speedLimit = [PreferencesManager shared].speedLimit;
            gSpeedBubble.hidden = ![PreferencesManager shared].speedBubbleEnabled;
        });
    }
}

// Hook ví dụ trên CarPlay Dashboard Window (iOS 15–18)
%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    if (![PreferencesManager shared].enabled) return;
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
    if ([bundleID isEqualToString:@"com.apple.CarPlayApp"]) {
        CPAttachSpeedBubbleIfNeeded(self);
    }
}
%end

// Hook ví dụ để phát âm chào khi kết nối CarPlay
%hook DBDashboardController
- (void)connectToCarPlay {
    %orig;
    if ([PreferencesManager shared].enabled) {
        CPPlayWelcomeSound();
    }
}
%end

// Ghi chú mở rộng cho developer:
// 1. App Bridge (Grab / be / Green SM / YouTube / TikTok):
//    Hook SBApplication / CRCarPlayAppPolicyEvaluator để cho phép app không có CarPlay entitlement.
// 2. Chia đôi màn hình (2–3 ô):
//    Quản lý FBScene / _UISceneLayerHostContainerView bên trong DBDashboardViewController.
// 3. Hoạt động khi iPhone khoá:
//    Cho phép scene hiển thị khi SpringBoard đang ở trạng thái SBLockStateAggregator locked.

%ctor {
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        CPReloadPrefs,
        (CFStringRef)kCarPlayProPrefsChangedNotification,
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
}
