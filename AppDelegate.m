#import "AppDelegate.h"
#import "BoardsViewController.h"
#import "DialogsViewController.h"
#import "ProfileViewController.h"
#import "MICIcons.h"
#import "ThemeManager.h"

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

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [[ThemeManager shared] backgroundColor];

    BoardsViewController *boardsVC = [[BoardsViewController alloc] initWithStyle:UITableViewStyleGrouped];
    MICNavController *boardsNav = [[MICNavController alloc] initWithRootViewController:boardsVC];
    boardsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Форум" image:[MICIcons forumIcon] tag:0];

    DialogsViewController *dialogsVC = [[DialogsViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *dialogsNav = [[MICNavController alloc] initWithRootViewController:dialogsVC];
    dialogsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Сообщения" image:[MICIcons messagesIcon] tag:1];

    ProfileViewController *profileVC = [[ProfileViewController alloc] initWithStyle:UITableViewStyleGrouped];
    MICNavController *profileNav = [[MICNavController alloc] initWithRootViewController:profileVC];
    profileNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Профиль" image:[MICIcons profileIcon] tag:2];

    UITabBarController *tabBar = [[UITabBarController alloc] init];
    tabBar.viewControllers = @[boardsNav, dialogsNav, profileNav];

    self.window.rootViewController = tabBar;
    [[ThemeManager shared] applyToWindow:self.window];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(themeChanged) name:MICThemeDidChangeNotification object:nil];

    [self.window makeKeyAndVisible];
    return YES;
}

- (void)themeChanged {
    [[ThemeManager shared] applyToWindow:self.window];
    if ([self.window.rootViewController isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tab = (UITabBarController *)self.window.rootViewController;
        for (UIViewController *vc in tab.viewControllers) {
            if ([vc respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) {
                [vc setNeedsStatusBarAppearanceUpdate];
            }
        }
    }
}

@end