#import "AppDelegate.h"
#import "FeedViewController.h"
#import "BoardsViewController.h"
#import "DialogsViewController.h"
#import "SocialViewController.h"
#import "ProfileViewController.h"
#import "MICIcons.h"
#import "ThemeManager.h"
#import "ApiService.h"

@interface MICNavController : UINavigationController
@end

@implementation MICNavController
- (UIStatusBarStyle)preferredStatusBarStyle {
    ThemeManager *tm = [ThemeManager shared];
    if (tm.colorTheme == MICColorThemeDark || tm.designStyle == MICDesignStyleSkeuomorphic) {
        return UIStatusBarStyleLightContent;
    }
    return UIStatusBarStyleDefault;
}
@end

@interface MICTabBarController : UITabBarController
@property (strong, nonatomic) UIView *md3TabBar;
@property (strong, nonatomic) UIView *md3TopLine;
@property (strong, nonatomic) NSMutableArray *md3Buttons;
@property (strong, nonatomic) NSMutableArray *md3IconViews;
@property (strong, nonatomic) NSMutableArray *md3Labels;
@property (strong, nonatomic) UIView *md3Pill;
- (void)refreshMD3TabBarAnimated:(BOOL)animated;
@end

@implementation MICTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.md3Buttons = [NSMutableArray array];
    self.md3IconViews = [NSMutableArray array];
    self.md3Labels = [NSMutableArray array];

    self.md3TabBar = [[UIView alloc] initWithFrame:CGRectZero];
    self.md3TopLine = [[UIView alloc] initWithFrame:CGRectZero];
    [self.md3TabBar addSubview:self.md3TopLine];

    self.md3Pill = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 58, 30)];
    self.md3Pill.layer.cornerRadius = 15.0;
    [self.md3TabBar addSubview:self.md3Pill];
    [self.view addSubview:self.md3TabBar];
}

- (void)setViewControllers:(NSArray *)viewControllers {
    [super setViewControllers:viewControllers];
    for (UIView *v in self.md3Buttons) [v removeFromSuperview];
    [self.md3Buttons removeAllObjects];
    [self.md3IconViews removeAllObjects];
    [self.md3Labels removeAllObjects];

    NSArray *titles = @[@"Лента", @"Форум", @"Чаты", @"Друзья", @"Профиль"];
    for (NSInteger i = 0; i < (NSInteger)viewControllers.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        [b addTarget:self action:@selector(tabTap:) forControlEvents:UIControlEventTouchUpInside];

        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectZero];
        iv.contentMode = UIViewContentModeCenter;
        iv.userInteractionEnabled = NO;
        [b addSubview:iv];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectZero];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.backgroundColor = [UIColor clearColor];
        lbl.text = (i < (NSInteger)titles.count) ? titles[i] : @"";
        lbl.userInteractionEnabled = NO;
        [b addSubview:lbl];

        [self.md3TabBar addSubview:b];
        [self.md3Buttons addObject:b];
        [self.md3IconViews addObject:iv];
        [self.md3Labels addObject:lbl];
    }
    [self refreshMD3TabBarAnimated:NO];
}

- (void)tabTap:(UIButton *)sender {
    self.selectedIndex = sender.tag;
    [self refreshMD3TabBarAnimated:YES];
}

- (void)setSelectedIndex:(NSUInteger)selectedIndex {
    [super setSelectedIndex:selectedIndex];
    [self refreshMD3TabBarAnimated:YES];
}

- (void)refreshMD3TabBarAnimated:(BOOL)animated {
    ThemeManager *tm = [ThemeManager shared];
    BOOL md3 = tm.betaDesignEnabled;
    self.tabBar.hidden = md3;
    self.md3TabBar.hidden = !md3;
    if (!md3) return;

    [self.view bringSubviewToFront:self.md3TabBar];
    self.md3TabBar.backgroundColor = [tm cellBackgroundColor];
    self.md3TopLine.backgroundColor = [tm outlineColor];
    self.md3Pill.backgroundColor = [tm primaryContainerColor];

    NSArray *icons = @[[MICIcons feedIcon], [MICIcons forumIcon], [MICIcons messagesIcon], [MICIcons friendsIcon], [MICIcons profileIcon]];
    for (NSInteger i = 0; i < (NSInteger)self.md3Buttons.count; i++) {
        BOOL sel = (i == (NSInteger)self.selectedIndex);
        UIImageView *iv = self.md3IconViews[i];
        UILabel *lbl = self.md3Labels[i];
        UIColor *col = sel ? [tm onPrimaryContainerColor] : [tm secondaryTextColor];
        if (i < (NSInteger)icons.count) iv.image = [MICIcons tintImage:icons[i] withColor:col];
        lbl.textColor = sel ? [tm textColor] : [tm secondaryTextColor];
        lbl.font = sel ? [UIFont boldSystemFontOfSize:11] : [UIFont systemFontOfSize:11];
    }

    NSInteger cnt = MAX(1, (NSInteger)self.md3Buttons.count);
    CGFloat bw = self.view.bounds.size.width / cnt;
    CGRect targetPill = CGRectMake(self.selectedIndex * bw + (bw - 58.0) / 2.0, 8.0, 58.0, 30.0);
    if (animated && bw > 0) {
        [UIView animateWithDuration:0.25 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
            self.md3Pill.frame = targetPill;
        } completion:nil];
    } else {
        self.md3Pill.frame = targetPill;
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (![ThemeManager shared].betaDesignEnabled) return;
    CGFloat w = self.view.bounds.size.width;
    CGFloat h = self.view.bounds.size.height;
    CGFloat barH = 68.0;
    self.md3TabBar.frame = CGRectMake(0, h - barH, w, barH);
    self.md3TopLine.frame = CGRectMake(0, 0, w, 0.5);

    NSInteger cnt = MAX(1, (NSInteger)self.md3Buttons.count);
    CGFloat bw = w / cnt;
    for (NSInteger i = 0; i < cnt; i++) {
        UIButton *b = self.md3Buttons[i];
        UIImageView *iv = self.md3IconViews[i];
        UILabel *lbl = self.md3Labels[i];
        b.frame = CGRectMake(i * bw, 0, bw, barH);
        iv.frame = CGRectMake((bw - 24.0) / 2.0, 11.0, 24.0, 24.0);
        lbl.frame = CGRectMake(2, 42.0, bw - 4, 16.0);
        if (i == (NSInteger)self.selectedIndex) {
            self.md3Pill.frame = CGRectMake(i * bw + (bw - 58.0) / 2.0, 8.0, 58.0, 30.0);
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

- (void)applicationDidBecomeActive:(UIApplication *)application { [self updateBadge]; }

- (void)themeChanged {
    [[ThemeManager shared] applyToWindow:self.window];
    if ([self.window.rootViewController isKindOfClass:[MICTabBarController class]]) {
        MICTabBarController *tab = (MICTabBarController *)self.window.rootViewController;
        [tab refreshMD3TabBarAnimated:NO];
        for (UIViewController *vc in tab.viewControllers) {
            if ([vc respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) [vc setNeedsStatusBarAppearanceUpdate];
        }
    }
}

@end