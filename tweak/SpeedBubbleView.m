#import "SpeedBubbleView.h"

@implementation SpeedBubbleView {
    UILabel *_speedLabel;
    UILabel *_unitLabel;
    UILabel *_limitBadge;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:CGRectMake(frame.origin.x, frame.origin.y, 72, 72)];
    if (self) {
        _speedLimit = 60;
        self.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.88];
        self.layer.cornerRadius = 36;
        self.layer.borderWidth = 3.0;
        self.layer.borderColor = [UIColor colorWithRed:0.10 green:0.72 blue:0.55 alpha:1.0].CGColor;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.45;
        self.layer.shadowRadius = 8;

        _speedLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 14, 72, 28)];
        _speedLabel.textAlignment = NSTextAlignmentCenter;
        _speedLabel.textColor = [UIColor whiteColor];
        _speedLabel.font = [UIFont boldSystemFontOfSize:24];
        _speedLabel.text = @"0";
        [self addSubview:_speedLabel];

        _unitLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 42, 72, 14)];
        _unitLabel.textAlignment = NSTextAlignmentCenter;
        _unitLabel.textColor = [UIColor lightGrayColor];
        _unitLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
        _unitLabel.text = @"km/h";
        [self addSubview:_unitLabel];

        _limitBadge = [[UILabel alloc] initWithFrame:CGRectMake(48, 48, 26, 26)];
        _limitBadge.backgroundColor = [UIColor whiteColor];
        _limitBadge.textColor = [UIColor blackColor];
        _limitBadge.textAlignment = NSTextAlignmentCenter;
        _limitBadge.font = [UIFont boldSystemFontOfSize:10];
        _limitBadge.layer.cornerRadius = 13;
        _limitBadge.layer.masksToBounds = YES;
        _limitBadge.layer.borderWidth = 2.5;
        _limitBadge.layer.borderColor = [UIColor redColor].CGColor;
        _limitBadge.text = @"60";
        [self addSubview:_limitBadge];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [self addGestureRecognizer:pan];
    }
    return self;
}

- (void)setSpeedLimit:(NSInteger)speedLimit {
    _speedLimit = speedLimit;
    _limitBadge.text = [NSString stringWithFormat:@"%ld", (long)speedLimit];
}

- (void)updateSpeedKmh:(NSInteger)speed {
    NSInteger clamped = MAX(0, speed);
    _speedLabel.text = [NSString stringWithFormat:@"%ld", (long)clamped];
    BOOL overspeed = (clamped > _speedLimit);
    UIColor *ring = overspeed
        ? [UIColor colorWithRed:1.0 green:0.30 blue:0.34 alpha:1.0]
        : [UIColor colorWithRed:0.10 green:0.72 blue:0.55 alpha:1.0];
    self.layer.borderColor = ring.CGColor;
}

- (void)handlePan:(UIPanGestureRecognizer *)gesture {
    UIView *superview = self.superview;
    if (!superview) return;
    CGPoint delta = [gesture translationInView:superview];
    CGPoint center = CGPointMake(self.center.x + delta.x, self.center.y + delta.y);
    center.x = MAX(36, MIN(superview.bounds.size.width - 36, center.x));
    center.y = MAX(36, MIN(superview.bounds.size.height - 36, center.y));
    self.center = center;
    [gesture setTranslation:CGPointZero inView:superview];
}

@end
