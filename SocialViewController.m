#import "SocialViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThemeManager.h"
#import "ChatViewController.h"

@interface SocialViewController () <UIAlertViewDelegate, UIActionSheetDelegate>
@property (strong, nonatomic) UISegmentedControl *seg;
@property (assign, nonatomic) NSInteger md3TabIndex;
@property (strong, nonatomic) NSArray *items;
@property (strong, nonatomic) MICFriend *selectedFriend;
@end

@implementation SocialViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Друзья";
    self.seg = [[UISegmentedControl alloc] initWithItems:@[@"Уведомл.", @"Друзья", @"Заявки"]];
    self.seg.selectedSegmentIndex = 0;
    [self.seg addTarget:self action:@selector(segChanged) forControlEvents:UIControlEventValueChanged];
    self.navigationItem.titleView = self.seg;

    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(loadData)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addFriendTap)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)segChanged {
    self.md3TabIndex = self.seg.selectedSegmentIndex;
    [self loadData];
}

- (void)chipTap:(UIButton *)sender {
    self.md3TabIndex = sender.tag;
    self.seg.selectedSegmentIndex = sender.tag;
    [self applyTheme];
    [self loadData];
}

- (void)applyTheme {
    ThemeManager *tm = [ThemeManager shared];
    [tm styleSegmentedControl:self.seg];
    if (tm.betaDesignEnabled) {
        self.tableView.tableHeaderView = [tm makeMD3ChipsHeader:@[@"Уведомл.", @"Друзья", @"Заявки"] selectedIndex:self.md3TabIndex width:self.view.bounds.size.width target:self action:@selector(chipTap:)];
        self.navigationItem.titleView = nil;
    } else {
        self.tableView.tableHeaderView = nil;
        self.navigationItem.titleView = self.seg;
    }
    [tm applyToTableView:self.tableView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self applyTheme];
    [self loadData];
}

- (void)loadData {
    if (![[ApiService sharedService] isLoggedIn]) { self.items = @[]; [self.tableView reloadData]; return; }
    NSInteger idx = [ThemeManager shared].betaDesignEnabled ? self.md3TabIndex : self.seg.selectedSegmentIndex;
    if (idx == 0) {
        [[ApiService sharedService] getNotificationsWithCompletion:^(NSArray *notifications, NSString *err) { if (notifications) { self.items = notifications; [self.tableView reloadData]; } }];
    } else if (idx == 1) {
        [[ApiService sharedService] getFriendsWithCompletion:^(NSArray *friends, NSString *err) { if (friends) { self.items = friends; [self.tableView reloadData]; } }];
    } else {
        [[ApiService sharedService] getIncomingRequestsWithCompletion:^(NSArray *requests, NSString *err) { if (requests) { self.items = requests; [self.tableView reloadData]; } }];
    }
}

- (void)addFriendTap {
    if (![[ApiService sharedService] isLoggedIn]) return;
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:@"Добавить в друзья" message:@"Введите логин (username):" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Добавить", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *u = [[alertView textFieldAtIndex:0].text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (u.length == 0) return;
        [[ApiService sharedService] friendAction:@"friends_add" username:u completion:^(BOOL ok, NSString *err) {
            [[[UIAlertView alloc] initWithTitle:ok ? @"Готово" : @"Ошибка" message:ok ? @"Заявка отправлена" : err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        }];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.items.count; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return [ThemeManager shared].betaDesignEnabled ? 82.0 : 54.0; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    id obj = self.items[indexPath.row];
    if ([obj isKindOfClass:[MICNotification class]]) {
        MICNotification *n = obj;
        NSString *t = n.isRead ? n.title : [NSString stringWithFormat:@"• %@", n.title ?: @"Уведомление"];
        [tm configureMD3Cell:cell title:t subtitle:[NSString stringWithFormat:@"%@ • %@", n.fromUser ?: @"", [ApiService formatDate:n.eventTime]] badge:(n.isRead ? nil : @"Новое")];
    } else {
        MICFriend *f = obj;
        NSString *name = f.realName.length > 0 ? [NSString stringWithFormat:@"%@ (@%@)", f.realName, f.username] : f.username;
        NSString *sub = (self.md3TabIndex == 2) ? @"Нажмите, чтобы принять или отклонить" : (f.isOnline ? @"В сети" : @"Не в сети");
        [tm configureMD3Cell:cell title:name subtitle:sub badge:(f.isOnline ? @"Онлайн" : nil)];
    }
    if (!tm.betaDesignEnabled) {
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    id obj = self.items[indexPath.row];
    if ([obj isKindOfClass:[MICNotification class]]) {
        MICNotification *n = obj;
        n.isRead = YES; [self.tableView reloadData];
        [[ApiService sharedService] markNotificationReadSource:n.source ?: @"forum" refId:n.refId ?: n.uniqueId completion:nil];
        if (n.url.length > 0) [[UIApplication sharedApplication] openURL:[NSURL URLWithString:n.url]];
    } else if ([obj isKindOfClass:[MICFriend class]]) {
        self.selectedFriend = obj;
        NSInteger idx = [ThemeManager shared].betaDesignEnabled ? self.md3TabIndex : self.seg.selectedSegmentIndex;
        UIActionSheet *as = (idx == 2)
            ? [[UIActionSheet alloc] initWithTitle:self.selectedFriend.username delegate:self cancelButtonTitle:@"Отмена" destructiveButtonTitle:@"Отклонить" otherButtonTitles:@"Принять в друзья", nil]
            : [[UIActionSheet alloc] initWithTitle:self.selectedFriend.username delegate:self cancelButtonTitle:@"Отмена" destructiveButtonTitle:@"Удалить из друзей" otherButtonTitles:@"Написать сообщение", nil];
        as.tag = (idx == 2) ? 2 : 1;
        [as showInView:self.view];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (!self.selectedFriend) return;
    if (actionSheet.tag == 2) {
        if (buttonIndex == 0) [[ApiService sharedService] friendAction:@"friends_remove" username:self.selectedFriend.username completion:^(BOOL ok, NSString *err) { [self loadData]; }];
        else if (buttonIndex == 1) [[ApiService sharedService] friendAction:@"friends_confirm" username:self.selectedFriend.username completion:^(BOOL ok, NSString *err) { [self loadData]; }];
    } else {
        if (buttonIndex == 0) [[ApiService sharedService] friendAction:@"friends_remove" username:self.selectedFriend.username completion:^(BOOL ok, NSString *err) { [self loadData]; }];
        else if (buttonIndex == 1) { ChatViewController *vc = [[ChatViewController alloc] initWithUser:self.selectedFriend.username]; [self.navigationController pushViewController:vc animated:YES]; }
    }
}

@end