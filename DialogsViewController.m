#import "DialogsViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ChatViewController.h"
#import "ThemeManager.h"

@interface DialogsViewController () <UIAlertViewDelegate>
@property (strong, nonatomic) NSArray *dialogs;
@property (strong, nonatomic) UIButton *fab;
@end

@implementation DialogsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Сообщения";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    UIBarButtonItem *ref = [[UIBarButtonItem alloc] initWithTitle:@"Обн." style:UIBarButtonItemStylePlain target:self action:@selector(loadDialogs)];
    UIBarButtonItem *add = [[UIBarButtonItem alloc] initWithTitle:@"+" style:UIBarButtonItemStylePlain target:self action:@selector(newDialogTap)];
    self.navigationItem.rightBarButtonItems = @[add, ref];
    self.fab = [[ThemeManager shared] makeFABWithTitle:@"✎" target:self action:@selector(newDialogTap)];
    [self.tableView addSubview:self.fab];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)applyTheme {
    ThemeManager *tm = [ThemeManager shared];
    [tm applyToTableView:self.tableView];
    [tm layoutFAB:self.fab inTableView:self.tableView];
}
- (void)viewDidLayoutSubviews { [super viewDidLayoutSubviews]; [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView]; }
- (void)scrollViewDidScroll:(UIScrollView *)scrollView { [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView]; }

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self applyTheme];
    [self loadDialogs];
}

- (void)loadDialogs {
    if (![[ApiService sharedService] isLoggedIn]) { self.dialogs = @[]; [self.tableView reloadData]; return; }
    [[ApiService sharedService] getImDialogsWithCompletion:^(NSArray *dialogs, NSString *errorMessage) {
        if (errorMessage) { [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show]; return; }
        self.dialogs = dialogs;
        [self.tableView reloadData];
    }];
}

- (void)newDialogTap {
    if (![[ApiService sharedService] isLoggedIn]) { [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Сначала войдите во вкладке Профиль" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show]; return; }
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:@"Новый диалог" message:@"Введите ник пользователя:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Открыть", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *user = [[alertView textFieldAtIndex:0].text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (user.length > 0) {
            ChatViewController *vc = [[ChatViewController alloc] initWithUser:user];
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.dialogs.count; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return [ThemeManager shared].betaDesignEnabled ? 82.0 : 54.0; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"DialogCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    ThemeManager *tm = [ThemeManager shared];
    MICImDialog *d = self.dialogs[indexPath.row];
    NSString *badge = d.unreadCount > 0 ? [NSString stringWithFormat:@"+%ld", (long)d.unreadCount] : nil;
    [tm configureMD3Cell:cell title:d.withUser subtitle:(d.lastBodyPreview ?: d.lastSubject ?: @"") badge:badge];
    if (!tm.betaDesignEnabled) {
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    MICImDialog *d = self.dialogs[indexPath.row];
    ChatViewController *vc = [[ChatViewController alloc] initWithUser:d.withUser];
    [self.navigationController pushViewController:vc animated:YES];
}

@end