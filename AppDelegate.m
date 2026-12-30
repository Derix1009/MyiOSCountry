#import "AppDelegate.h"
#import "FeedViewController.h"
#import "BoardsViewController.h"
#import "DialogsViewController.h"
#import "SocialViewController.h"
#import "ProfileViewController.h"
#import "MICIcons.h"
#import "ThemeManager.h"
#import "ApiService.h"
#import <objc/message.h>

@interface MICNavController : UINavigationController <UINavigationControllerDelegate>
@property (strong, nonatomic) UIView *md3Bar;
@property (strong, nonatomic) UILabel *md3TitleLabel;
@property (strong, nonatomic) UIButton *md3BackBtn;
@property (strong, nonatomic) NSMutableArray *md3RightBtns;
- (void)refreshMD3Bar;
@end

@implementation MICNavController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.delegate = self;
    self.md3RightBtns = [NSMutableArray array];

    self.md3Bar = [[UIView alloc] initWithFrame:CGRectZero];
    self.md3BackBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.md3BackBtn setTitle:@"←" forState:UIControlStateNormal];
    self.md3BackBtn.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    [self.md3BackBtn addTarget:self action:@selector(md3BackTap) forControlEvents:UIControlEventTouchUpInside];
    [self.md3Bar addSubview:self.md3BackBtn];

    self.md3TitleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.md3TitleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.md3TitleLabel.backgroundColor = [UIColor clearColor];
    [self.md3Bar addSubview:self.md3TitleLabel];

    [self.view addSubview:self.md3Bar];
}

- (void)md3BackTap {
    [self popViewControllerAnimated:YES];
}

- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated {
    [self refreshMD3Bar];
}

- (void)refreshMD3Bar {
    ThemeManager *tm = [ThemeManager shared];
    BOOL md3 = tm.betaDesignEnabled;
    if (self.navigationBarHidden != md3) {
        [self setNavigationBarHidden:md3 animated:NO];
    }
    self.md3Bar.hidden = !md3;
    if (!md3) return;

    [self.view bringSubviewToFront:self.md3Bar];
    self.md3Bar.backgroundColor = [tm cellBackgroundColor];
    self.md3TitleLabel.textColor = [tm textColor];
    [self.md3BackBtn setTitleColor:[tm accentColor] forState:UIControlStateNormal];

    UIViewController *topVC = self.topViewController;
    self.md3TitleLabel.text = topVC.title ?: @"MyiOSCountry";
    self.md3BackBtn.hidden = (self.viewControllers.count <= 1);

    for (UIView *v in self.md3RightBtns) [v removeFromSuperview];
    [self.md3RightBtns removeAllObjects];

    NSArray *items = topVC.navigationItem.rightBarButtonItems;
    if (!items && topVC.navigationItem.rightBarButtonItem) items = @[topVC.navigationItem.rightBarButtonItem];

    for (NSInteger i = 0; i < (NSInteger)items.count; i++) {
        UIBarButtonItem *item = items[i];
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        b.titleLabel.font = [UIFont boldSystemFontOfSize:14];
        [b setTitleColor:[tm accentColor] forState:UIControlStateNormal];
        NSString *t = item.title;
        if (!t) t = @"•••";
        [b setTitle:t forState:UIControlStateNormal];
        [b addTarget:self action:@selector(md3RightTap:) forControlEvents:UIControlEventTouchUpInside];
        [self.md3Bar addSubview:b];
        [self.md3RightBtns addObject:b];
    }
    [self.view setNeedsLayout];
}

- (void)md3RightTap:(UIButton *)sender {
    UIViewController *topVC = self.topViewController;
    NSArray *items = topVC.navigationItem.rightBarButtonItems;
    if (!items && topVC.navigationItem.rightBarButtonItem) items = @[topVC.navigationItem.rightBarButtonItem];
    if (sender.tag >= 0 && sender.tag < (NSInteger)items.count) {
        UIBarButtonItem *item = items[sender.tag];
        if (item.target && item.action && [item.target respondsToSelector:item.action]) {
            ((void (*)(id, SEL, id))objc_msgSend)(item.target, item.action, item);
        }
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (![ThemeManager shared].betaDesignEnabled) return;

    CGRect sf = [[UIApplication sharedApplication] statusBarFrame];
    CGFloat topPad = MIN(sf.size.width, sf.size.height);
    if (topPad < 20.0) topPad = 20.0;
    CGFloat barH = topPad + 56.0;
    CGFloat w = self.view.bounds.size.width;

    self.md3Bar.frame = CGRectMake(0, 0, w, barH);
    CGFloat y = topPad + 8.0;
    CGFloat leftX = self.md3BackBtn.hidden ? 16.0 : 52.0;
    self.md3BackBtn.frame = CGRectMake(8, y, 40, 40);

    CGFloat rightX = w - 10.0;
    for (UIButton *b in self.md3RightBtns) {
        CGFloat bw = MAX(42.0, [b.currentTitle sizeWithFont:b.titleLabel.font].width + 16.0);
        rightX -= bw;
        b.frame = CGRectMake(rightX, y, bw, 40);
        rightX -= 4.0;
    }
    self.md3TitleLabel.frame = CGRectMake(leftX, y, MAX(80.0, rightX - leftX - 8.0), 40);

    CGFloat bottomPad = 64.0;
    if (self.tabBarController && !self.tabBarController.tabBar.hidden) bottomPad = 0;
    self.topViewController.view.frame = CGRectMake(0, barH, w, self.view.bounds.size.height - barH - bottomPad);
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    ThemeManager *tm = [ThemeManager shared];
    if (tm.colorTheme == MICColorThemeDark || (tm.designStyle == MICDesignStyleSkeuomorphic && !tm.betaDesignEnabled)) {
        return UIStatusBarStyleLightContent;
    }
    return UIStatusBarStyleDefault;
}

@end

@interface MICTabBarController : UITabBarController
@property (strong, nonatomic) UIView *md3TabBar;
@property (strong, nonatomic) NSMutableArray *md3Buttons;
@property (strong, nonatomic) UIView *md3Pill;
- (void)refreshMD3TabBar;
@end

@implementation MICTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.md3Buttons = [NSMutableArray array];
    self.md3TabBar = [[UIView alloc] initWithFrame:CGRectZero];
    self.md3Pill = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 56, 32)];
    self.md3Pill.layer.cornerRadius = 16.0;
    [self.md3TabBar addSubview:self.md3Pill];
    [self.view addSubview:self.md3TabBar];
}

- (void)setViewControllers:(NSArray *)viewControllers {
    [super setViewControllers:viewControllers];
    for (UIView *v in self.md3Buttons) [v removeFromSuperview];
    [self.md3Buttons removeAllObjects];
    NSArray *titles = @[@"Лента", @"Форум", @"Чаты", @"Друзья", @"Профиль"];
    for (NSInteger i = 0; i < (NSInteger)viewControllers.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        b.titleLabel.font = [UIFont systemFontOfSize:11];
        [b setTitle:(i < (NSInteger)titles.count ? titles[i] : @"") forState:UIControlStateNormal];
        [b addTarget:self action:@selector(tabTap:) forControlEvents:UIControlEventTouchUpInside];
        [self.md3TabBar addSubview:b];
        [self.md3Buttons addObject:b];
    }
    [self refreshMD3TabBar];
}

- (void)tabTap:(UIButton *)sender {
    self.selectedIndex = sender.tag;
    [self refreshMD3TabBar];
}

- (void)setSelectedIndex:(NSUInteger)selectedIndex {
    [super setSelectedIndex:selectedIndex];
    [self refreshMD3TabBar];
}

- (void)refreshMD3TabBar {
    ThemeManager *tm = [ThemeManager shared];
    BOOL md3 = tm.betaDesignEnabled;
    self.tabBar.hidden = md3;
    self.md3TabBar.hidden = !md3;
    if (!md3) return;

    [self.view bringSubviewToFront:self.md3TabBar];
    self.md3TabBar.backgroundColor = [tm cellBackgroundColor];
    self.md3Pill.backgroundColor = [tm primaryContainerColor];
    for (NSInteger i = 0; i < (NSInteger)self.md3Buttons.count; i++) {
        UIButton *b = self.md3Buttons[i];
        BOOL sel = (i == (NSInteger)self.selectedIndex);
        [b setTitleColor:(sel ? [tm onPrimaryContainerColor] : [tm secondaryTextColor]) forState:UIControlStateNormal];
        b.titleLabel.font = sel ? [UIFont boldSystemFontOfSize:12] : [UIFont systemFontOfSize:11];
    }
    [self.view setNeedsLayout];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (![ThemeManager shared].betaDesignEnabled) return;
    CGFloat w = self.view.bounds.size.width;
    CGFloat h = self.view.bounds.size.height;
    CGFloat barH = 64.0;
    self.md3TabBar.frame = CGRectMake(0, h - barH, w, barH);
    NSInteger cnt = MAX(1, (NSInteger)self.md3Buttons.count);
    CGFloat bw = w / cnt;
    for (NSInteger i = 0; i < cnt; i++) {
        UIButton *b = self.md3Buttons[i];
        b.frame = CGRectMake(i * bw, 0, bw, barH);
        if (i == (NSInteger)self.selectedIndex) {
            self.md3Pill.frame = CGRectMake(i * bw + (bw - 64.0) / 2.0, 14.0, 64.0, 36.0);
        }
    }
}

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [[ThemeManager shared] backgroundColor];

    FeedViewController *feedVC = [[FeedViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *feedNav = [[MICNavController alloc] initWithRootViewController:feedVC];
    feedNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Лента" image:[MICIcons feedIcon] tag:0];

    BoardsViewController *boardsVC = [[BoardsViewController alloc] initWithStyle:UITableViewStyleGrouped];
    MICNavController *boardsNav = [[MICNavController alloc] initWithRootViewController:boardsVC];
    boardsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Форум" image:[MICIcons forumIcon] tag:1];

    DialogsViewController *dialogsVC = [[DialogsViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *dialogsNav = [[MICNavController alloc] initWithRootViewController:dialogsVC];
    dialogsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Сообщения" image:[MICIcons messagesIcon] tag:2];

    SocialViewController *socialVC = [[SocialViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *socialNav = [[MICNavController alloc] initWithRootViewController:socialVC];
    socialNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Друзья" image:[MICIcons friendsIcon] tag:3];

    ProfileViewController *profileVC = [[ProfileViewController alloc] initWithStyle:UITableViewStyleGrouped];
    MICNavController *profileNav = [[MICNavController alloc] initWithRootViewController:profileVC];
    profileNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Профиль" image:[MICIcons profileIcon] tag:4];

    MICTabBarController *tabBar = [[MICTabBarController alloc] init];
    tabBar.viewControllers = @[feedNav, boardsNav, dialogsNav, socialNav, profileNav];

    self.window.rootViewController = tabBar;
    [[ThemeManager shared] applyToWindow:self.window];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(themeChanged) name:MICThemeDidChangeNotification object:nil];

    [self updateBadge];
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)updateBadge {
    [[ApiService sharedService] getImUnreadCountWithCompletion:^(NSInteger total) {
        [UIApplication sharedApplication].applicationIconBadgeNumber = total;
        if ([self.window.rootViewController isKindOfClass:[UITabBarController class]]) {
            UITabBarController *tab = (UITabBarController *)self.window.rootViewController;
            UIViewController *msgTab = tab.viewControllers[2];
            msgTab.tabBarItem.badgeValue = total > 0 ? [NSString stringWithFormat:@"%ld", (long)total] : nil;
        }
    }];
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [self updateBadge];
}

- (void)themeChanged {
    [[ThemeManager shared] applyToWindow:self.window];
    if ([self.window.rootViewController isKindOfClass:[MICTabBarController class]]) {
        MICTabBarController *tab = (MICTabBarController *)self.window.rootViewController;
        [tab refreshMD3TabBar];
        for (UIViewController *vc in tab.viewControllers) {
            if ([vc isKindOfClass:[MICNavController class]]) {
                [(MICNavController *)vc refreshMD3Bar];
            }
            if ([vc respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) {
                [vc setNeedsStatusBarAppearanceUpdate];
            }
        }
    }
}

@end