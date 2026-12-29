#import "MainTabBarController.h"
#import <AVFoundation/AVFoundation.h>

#if __has_include(<rootless.h>)
#import <rootless.h>
#define CP_APP_PREFS_PATH ROOT_PATH_NS(@"/var/mobile/Library/Preferences/com.namkhanh.carplaypro.prefs.plist")
#else
#define CP_APP_PREFS_PATH @"/var/mobile/Library/Preferences/com.namkhanh.carplaypro.prefs.plist"
#endif

static NSString *const kPrefsNotify = @"com.namkhanh.carplaypro.prefs/ReloadPrefs";

static NSMutableDictionary *CPLoadPrefs(void) {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:CP_APP_PREFS_PATH];
    return d ? [d mutableCopy] : [NSMutableDictionary dictionary];
}

static void CPSavePrefs(NSDictionary *prefs) {
    [prefs writeToFile:CP_APP_PREFS_PATH atomically:YES];
    CFNotificationCenterPostNotification(
        CFNotificationCenterGetDarwinNotifyCenter(),
        (CFStringRef)kPrefsNotify,
        NULL,
        NULL,
        true
    );
}

#pragma mark - Settings Tab

@interface CPSettingsViewController : UITableViewController
@end

@implementation CPSettingsViewController {
    NSMutableDictionary *_prefs;
    NSArray<NSDictionary *> *_items;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Cài đặt";
    _prefs = CPLoadPrefs();
    _items = @[
        @{@"key": @"enabled", @"title": @"Bật CarPlay Pro", @"default": @YES},
        @{@"key": @"speedBubbleEnabled", @"title": @"Bong bóng tốc độ GPS", @"default": @YES},
        @{@"key": @"keepActiveWhenLocked", @"title": @"Chạy khi iPhone khoá", @"default": @YES},
        @{@"key": @"splitScreenEnabled", @"title": @"Chia đôi màn hình", @"default": @YES},
        @{@"key": @"welcomeSoundEnabled", @"title": @"Âm chào lên / xuống xe", @"default": @YES},
        @{@"key": @"voiceAssistantEnabled", @"title": @"Trợ lý giọng nói (1 chạm)", @"default": @YES},
        @{@"key": @"hideAppLabels", @"title": @"Ẩn tên ứng dụng trên xe", @"default": @NO},
    ];
    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? _items.count : 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"Tuỳ chọn CarPlay Pro" : @"Giới hạn tốc độ";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (indexPath.section == 0) {
        NSDictionary *item = _items[indexPath.row];
        cell.textLabel.text = item[@"title"];
        UISwitch *sw = [[UISwitch alloc] init];
        sw.onTintColor = [UIColor colorWithRed:0.00 green:0.40 blue:0.30 alpha:1.0];
        NSString *key = item[@"key"];
        sw.on = _prefs[key] ? [_prefs[key] boolValue] : [item[@"default"] boolValue];
        sw.tag = indexPath.row;
        [sw addTarget:self action:@selector(toggleChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else {
        UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"50", @"60", @"80", @"100"]];
        NSInteger limit = _prefs[@"speedLimit"] ? [_prefs[@"speedLimit"] integerValue] : 60;
        NSArray *vals = @[@50, @60, @80, @100];
        NSUInteger idx = [vals indexOfObject:@(limit)];
        seg.selectedSegmentIndex = (idx == NSNotFound) ? 1 : idx;
        [seg addTarget:self action:@selector(limitChanged:) forControlEvents:UIControlEventValueChanged];
        cell.textLabel.text = @"Cảnh báo (km/h)";
        cell.accessoryView = seg;
    }
    return cell;
}

- (void)toggleChanged:(UISwitch *)sender {
    NSString *key = _items[sender.tag][@"key"];
    _prefs[key] = @(sender.isOn);
    CPSavePrefs(_prefs);
}

- (void)limitChanged:(UISegmentedControl *)sender {
    NSArray *vals = @[@50, @60, @80, @100];
    _prefs[@"speedLimit"] = vals[sender.selectedSegmentIndex];
    CPSavePrefs(_prefs);
}

@end

#pragma mark - Home / Overview Tab

@interface CPHomeViewController : UIViewController
@end

@implementation CPHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"CarPlay Pro";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:scroll];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 12;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-16],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-24],
    ]];

    UILabel *hero = [[UILabel alloc] init];
    hero.text = @"Làm được những gì CarPlay thường không làm được.";
    hero.font = [UIFont boldSystemFontOfSize:20];
    hero.numberOfLines = 0;
    [stack addArrangedSubview:hero];

    UILabel *sub = [[UILabel alloc] init];
    sub.text = @"Phiên bản 1.0.7 · Hỗ trợ iOS 15–18 (Rootless)";
    sub.font = [UIFont systemFontOfSize:13];
    sub.textColor = [UIColor secondaryLabelColor];
    [stack addArrangedSubview:sub];

    NSArray *features = @[
        @"• Bong bóng tốc độ GPS kéo thả, viền đỏ khi vượt giới hạn.",
        @"• Âm chào riêng khi lên xe và xuống xe.",
        @"• Trang Cài đặt ngay trong app & trong Cài đặt iPhone.",
        @"• Đã sẵn sàng mở rộng App Bridge, chia đôi màn hình, mã QR."
    ];
    for (NSString *line in features) {
        UILabel *l = [[UILabel alloc] init];
        l.text = line;
        l.font = [UIFont systemFontOfSize:15];
        l.numberOfLines = 0;
        [stack addArrangedSubview:l];
    }

    UIButton *soundBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [soundBtn setTitle:@"Nghe thử âm chào (System Sound)" forState:UIControlStateNormal];
    soundBtn.backgroundColor = [UIColor colorWithRed:0.00 green:0.40 blue:0.30 alpha:1.0];
    [soundBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    soundBtn.layer.cornerRadius = 12;
    soundBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    [soundBtn.heightAnchor constraintEqualToConstant:46].active = YES;
    [soundBtn addTarget:self action:@selector(playTestSound) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:soundBtn];
}

- (void)playTestSound {
    AudioServicesPlaySystemSound(1057);
}

@end

#pragma mark - License Tab

@interface CPLicenseViewController : UIViewController
@end

@implementation CPLicenseViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Giấy phép";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    UILabel *lbl = [[UILabel alloc] init];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;
    lbl.numberOfLines = 0;
    lbl.textAlignment = NSTextAlignmentCenter;
    lbl.text = @"CarPlay Pro v1.0.7\n\nTrạng thái: Đang hoạt động (Miễn phí)\n\nGói được cài đặt qua nguồn Sileo của bạn.";
    lbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    [self.view addSubview:lbl];

    [NSLayoutConstraint activateConstraints:@[
        [lbl.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [lbl.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [lbl.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [lbl.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
    ]];
}

@end

#pragma mark - TabBar Controller

@implementation MainTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tabBar.tintColor = [UIColor colorWithRed:0.00 green:0.40 blue:0.30 alpha:1.0];

    UINavigationController *homeNav = [[UINavigationController alloc] initWithRootViewController:[[CPHomeViewController alloc] init]];
    homeNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Trang chủ" image:[UIImage systemImageNamed:@"car.fill"] tag:0];

    UINavigationController *settingsNav = [[UINavigationController alloc] initWithRootViewController:[[CPSettingsViewController alloc] init]];
    settingsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Cài đặt" image:[UIImage systemImageNamed:@"slider.horizontal.3"] tag:1];

    UINavigationController *licNav = [[UINavigationController alloc] initWithRootViewController:[[CPLicenseViewController alloc] init]];
    licNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Giấy phép" image:[UIImage systemImageNamed:@"key.fill"] tag:2];

    self.viewControllers = @[homeNav, settingsNav, licNav];
}

@end
