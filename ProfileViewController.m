#import "ProfileViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThemeManager.h"
#import "SettingsViewController.h"
#import "AboutViewController.h"

@interface ProfileViewController () <UITextFieldDelegate>
@property (strong, nonatomic) UITextField *userField;
@property (strong, nonatomic) UITextField *passField;
@property (strong, nonatomic) MICProfile *profile;
@end

@implementation ProfileViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Профиль";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }

    self.userField = [[UITextField alloc] initWithFrame:CGRectMake(15, 7, 260, 30)];
    self.userField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.userField.placeholder = @"Логин";
    self.userField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.userField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.userField.returnKeyType = UIReturnKeyNext;
    self.userField.delegate = self;

    self.passField = [[UITextField alloc] initWithFrame:CGRectMake(15, 7, 260, 30)];
    self.passField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.passField.placeholder = @"Пароль";
    self.passField.secureTextEntry = YES;
    self.passField.returnKeyType = UIReturnKeyDone;
    self.passField.delegate = self;

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    tap.cancelsTouchesInView = NO;
    [self.tableView addGestureRecognizer:tap];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self applyTheme];
    if ([[ApiService sharedService] isLoggedIn]) {
        [[ApiService sharedService] getProfileForUsername:nil completion:^(MICProfile *profile, NSString *errorMessage) {
            if (profile) {
                self.profile = profile;
                [self.tableView reloadData];
            }
        }];
    }
}

- (void)applyTheme {
    ThemeManager *tm = [ThemeManager shared];
    self.userField.textColor = [tm textColor];
    self.passField.textColor = [tm textColor];
    [self.tableView setBackgroundColor:[tm backgroundColor]];
    self.tableView.backgroundView = nil;
    [self.tableView reloadData];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (textField == self.userField) {
        [self.passField becomeFirstResponder];
    } else {
        [textField resignFirstResponder];
    }
    return YES;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return [[ApiService sharedService] isLoggedIn] ? @"Аккаунт" : @"Вход в аккаунт";
    if (section == 1) return @"Меню";
    return @"Подключение";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return [[ApiService sharedService] isLoggedIn] ? 4 : 3;
    }
    if (section == 1) return 2;
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.detailTextLabel.textColor = [tm secondaryTextColor];
    cell.detailTextLabel.adjustsFontSizeToFitWidth = YES;

    if (indexPath.section == 0) {
        if (![[ApiService sharedService] isLoggedIn]) {
            if (indexPath.row == 0) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                self.userField.frame = CGRectMake(15, 7, cell.contentView.bounds.size.width - 30, 30);
                [cell.contentView addSubview:self.userField];
            } else if (indexPath.row == 1) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                self.passField.frame = CGRectMake(15, 7, cell.contentView.bounds.size.width - 30, 30);
                [cell.contentView addSubview:self.passField];
            } else {
                cell.textLabel.text = @"Войти";
                cell.textLabel.textColor = [tm accentColor];
                cell.textLabel.textAlignment = NSTextAlignmentCenter;
            }
        } else {
            if (indexPath.row == 0) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.textLabel.text = @"Имя";
                cell.detailTextLabel.text = self.profile.name ?: [ApiService sharedService].savedUsername;
            } else if (indexPath.row == 1) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.textLabel.text = @"Сообщений";
                cell.detailTextLabel.text = self.profile ? [NSString stringWithFormat:@"%ld", (long)self.profile.posts] : @"...";
            } else if (indexPath.row == 2) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.textLabel.text = @"Репутация";
                cell.detailTextLabel.text = self.profile ? [NSString stringWithFormat:@"%ld", (long)self.profile.rep] : @"...";
            } else {
                cell.textLabel.text = @"Выйти из аккаунта";
                cell.textLabel.textColor = [UIColor redColor];
            }
        }
    } else if (indexPath.section == 1) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Настройки";
        } else {
            cell.textLabel.text = @"О приложении";
        }
    } else {
        cell.textLabel.text = @"Сервер";
        cell.detailTextLabel.text = [ApiService sharedService].baseUrl;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self dismissKeyboard];

    if (indexPath.section == 0) {
        if (![[ApiService sharedService] isLoggedIn] && indexPath.row == 2) {
            NSString *u = self.userField.text ?: @"";
            NSString *p = self.passField.text ?: @"";
            if (u.length == 0 || p.length == 0) return;
            [[ApiService sharedService] loginWithUsername:u password:p completion:^(BOOL success, NSString *errorMessage) {
                if (!success) {
                    [[[UIAlertView alloc] initWithTitle:@"Ошибка входа" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
                    return;
                }
                [self viewWillAppear:NO];
            }];
        } else if ([[ApiService sharedService] isLoggedIn] && indexPath.row == 3) {
            [[ApiService sharedService] logout];
            self.profile = nil;
            [self.tableView reloadData];
        }
    } else if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            SettingsViewController *vc = [[SettingsViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:vc animated:YES];
        } else {
            AboutViewController *vc = [[AboutViewController alloc] initWithStyle:UITableViewStyleGrouped];
            [self.navigationController pushViewController:vc animated:YES];
        }
    } else if (indexPath.section == 2) {
        ApiService *api = [ApiService sharedService];
        api.baseUrl = [api.baseUrl isEqualToString:MICBaseUrlPrimary] ? MICBaseUrlSecondary : MICBaseUrlPrimary;
        [self.tableView reloadData];
    }
}

@end