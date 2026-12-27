#import "EditProfileViewController.h"
#import "ApiService.h"
#import "ThemeManager.h"

@interface EditProfileViewController () <UITextFieldDelegate>
@property (strong, nonatomic) UITextField *nameField;
@property (strong, nonatomic) UITextField *locField;
@property (strong, nonatomic) UITextField *statusField;
@property (strong, nonatomic) UITextField *sigField;
@property (strong, nonatomic) UITextField *oldPassField;
@property (strong, nonatomic) UITextField *updatedPassField;
@end

@implementation EditProfileViewController

- (UITextField *)makeField:(NSString *)ph secure:(BOOL)sec {
    UITextField *f = [[UITextField alloc] initWithFrame:CGRectMake(15, 7, 260, 30)];
    f.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    f.placeholder = ph;
    f.secureTextEntry = sec;
    f.returnKeyType = UIReturnKeyDone;
    f.delegate = self;
    f.textColor = [[ThemeManager shared] textColor];
    return f;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Настройки профиля";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    self.nameField = [self makeField:@"Отображаемое имя" secure:NO];
    self.locField = [self makeField:@"Город" secure:NO];
    self.statusField = [self makeField:@"Личный текст" secure:NO];
    self.sigField = [self makeField:@"Подпись" secure:NO];
    self.oldPassField = [self makeField:@"Старый пароль" secure:YES];
    self.updatedPassField = [self makeField:@"Новый пароль" secure:YES];
    [[ThemeManager shared] applyToTableView:self.tableView];

    if ([[ApiService sharedService] isLoggedIn]) {
        [[ApiService sharedService] getProfileForUsername:nil completion:^(MICProfile *p, NSString *err) {
            if (p) {
                self.nameField.text = p.name;
                self.locField.text = p.location;
                self.statusField.text = p.personalText;
                self.sigField.text = p.signature;
            }
        }];
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField { [textField resignFirstResponder]; return YES; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"Данные профиля" : @"Смена пароля";
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 5 : 3;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    CGFloat w = cell.contentView.bounds.size.width - 30;
    if (indexPath.section == 0) {
        if (indexPath.row < 4) {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UITextField *f = @[self.nameField, self.locField, self.statusField, self.sigField][indexPath.row];
            f.frame = CGRectMake(15, 7, w, 30);
            [cell.contentView addSubview:f];
        } else {
            cell.textLabel.text = @"Сохранить профиль";
            cell.textLabel.textColor = [tm accentColor];
            cell.textLabel.textAlignment = NSTextAlignmentCenter;
        }
    } else {
        if (indexPath.row < 2) {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UITextField *f = (indexPath.row == 0) ? self.oldPassField : self.updatedPassField;
            f.frame = CGRectMake(15, 7, w, 30);
            [cell.contentView addSubview:f];
        } else {
            cell.textLabel.text = @"Сменить пароль";
            cell.textLabel.textColor = [tm accentColor];
            cell.textLabel.textAlignment = NSTextAlignmentCenter;
        }
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self.view endEditing:YES];
    if (indexPath.section == 0 && indexPath.row == 4) {
        NSMutableDictionary *d = [NSMutableDictionary dictionary];
        if (self.nameField.text) d[@"real_name"] = self.nameField.text;
        if (self.locField.text) d[@"location"] = self.locField.text;
        if (self.statusField.text) d[@"personal_text"] = self.statusField.text;
        if (self.sigField.text) d[@"signature"] = self.sigField.text;
        [[ApiService sharedService] editProfileWithFields:d completion:^(BOOL ok, NSString *err) {
            [[[UIAlertView alloc] initWithTitle:ok ? @"Успех" : @"Ошибка" message:ok ? @"Профиль обновлён" : err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        }];
    } else if (indexPath.section == 1 && indexPath.row == 2) {
        if (self.oldPassField.text.length == 0 || self.updatedPassField.text.length == 0) return;
        [[ApiService sharedService] changePasswordOld:self.oldPassField.text newPass:self.updatedPassField.text completion:^(BOOL ok, NSString *err) {
            [[[UIAlertView alloc] initWithTitle:ok ? @"Успех" : @"Ошибка" message:ok ? @"Пароль изменён" : err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        }];
    }
}

@end