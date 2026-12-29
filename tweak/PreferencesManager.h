#import <Foundation/Foundation.h>

extern NSString *const kCarPlayProPrefsDomain;
extern NSString *const kCarPlayProPrefsChangedNotification;

@interface PreferencesManager : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, assign, readonly) BOOL speedBubbleEnabled;
@property (nonatomic, assign, readonly) NSInteger speedLimit;
@property (nonatomic, assign, readonly) BOOL hideAppLabels;
@property (nonatomic, assign, readonly) NSInteger gridColumns;
@property (nonatomic, assign, readonly) BOOL keepActiveWhenLocked;
@property (nonatomic, assign, readonly) BOOL welcomeSoundEnabled;
@property (nonatomic, assign, readonly) BOOL splitScreenEnabled;
@property (nonatomic, assign, readonly) BOOL voiceAssistantEnabled;

+ (instancetype)shared;
- (void)reload;

@end
