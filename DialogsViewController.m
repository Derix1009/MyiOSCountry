#import "DialogsViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ChatViewController.h"
#import "ThemeManager.h"

@interface DialogsViewController () <UIAlertViewDelegate>
@property (strong, nonatomic) NSArray *dialogs;
@end

@implementation DialogsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Сообщения";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(loadDialogs)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(newDialogTap)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self applyTheme];
    [self loadDialogs];
}

- (void)loadDialogs {
    if (![[ApiService sharedService] isLoggedIn]) {
        self.dialogs = @[];
        [self.tableView reloadData];
        return;
    }
    [[ApiService sharedService] getImDialogsWithCompletion:^(NSArray *dialogs, NSString *errorMessage) {
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        self.dialogs = dialogs;
        [self.tableView reloadData];
    }];
}

- (void)newDialogTap {
    if (![[ApiService sharedService] isLoggedIn]) {
        [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Сначала войдите во вкладке Профиль" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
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

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dialogs.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"DialogCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    ThemeManager *tm = [ThemeManager shared];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.detailTextLabel.textColor = [tm secondaryTextColor];

    MICImDialog *d = self.dialogs[indexPath.row];
    cell.textLabel.text = d.unreadCount > 0 ? [NSString stringWithFormat:@"%@ (%ld)", d.withUser, (long)d.unreadCount] : d.withUser;
    cell.detailTextLabel.text = d.lastBodyPreview ?: d.lastSubject ?: @"";
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    MICImDialog *d = self.dialogs[indexPath.row];
    ChatViewController *vc = [[ChatViewController alloc] initWithUser:d.withUser];
    [self.navigationController pushViewController:vc animated:YES];
}

@end