#import "PreferencesManager.h"

#if __has_include(<rootless.h>)
#import <rootless.h>
#define CP_PREFS_PATH ROOT_PATH_NS(@"/var/mobile/Library/Preferences/com.namkhanh.carplaypro.prefs.plist")
#else
#define CP_PREFS_PATH @"/var/mobile/Library/Preferences/com.namkhanh.carplaypro.prefs.plist"
#endif

NSString *const kCarPlayProPrefsDomain = @"com.namkhanh.carplaypro.prefs";
NSString *const kCarPlayProPrefsChangedNotification = @"com.namkhanh.carplaypro.prefs/ReloadPrefs";

@implementation PreferencesManager {
    NSDictionary *_prefs;
}

+ (instancetype)shared {
    static PreferencesManager *instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[PreferencesManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self reload];
    }
    return self;
}

- (void)reload {
    NSDictionary *loaded = [NSDictionary dictionaryWithContentsOfFile:CP_PREFS_PATH];
    if (!loaded) {
        loaded = [[NSUserDefaults standardUserDefaults] persistentDomainForName:kCarPlayProPrefsDomain];
    }
    _prefs = loaded ?: @{};
}

- (BOOL)boolForKey:(NSString *)key defaultValue:(BOOL)def {
    id val = _prefs[key];
    return val ? [val boolValue] : def;
}

- (NSInteger)intForKey:(NSString *)key defaultValue:(NSInteger)def {
    id val = _prefs[key];
    return val ? [val integerValue] : def;
}

- (BOOL)enabled { return [self boolForKey:@"enabled" defaultValue:YES]; }
- (BOOL)speedBubbleEnabled { return [self boolForKey:@"speedBubbleEnabled" defaultValue:YES]; }
- (NSInteger)speedLimit { return [self intForKey:@"speedLimit" defaultValue:60]; }
- (BOOL)hideAppLabels { return [self boolForKey:@"hideAppLabels" defaultValue:NO]; }
- (NSInteger)gridColumns { return MAX(3, MIN(6, [self intForKey:@"gridColumns" defaultValue:4])); }
- (BOOL)keepActiveWhenLocked { return [self boolForKey:@"keepActiveWhenLocked" defaultValue:YES]; }
- (BOOL)welcomeSoundEnabled { return [self boolForKey:@"welcomeSoundEnabled" defaultValue:YES]; }
- (BOOL)splitScreenEnabled { return [self boolForKey:@"splitScreenEnabled" defaultValue:YES]; }
- (BOOL)voiceAssistantEnabled { return [self boolForKey:@"voiceAssistantEnabled" defaultValue:YES]; }

@end
