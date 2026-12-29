#import <UIKit/UIKit.h>

@interface SpeedBubbleView : UIView

@property (nonatomic, assign) NSInteger speedLimit;

- (void)updateSpeedKmh:(NSInteger)speed;

@end
