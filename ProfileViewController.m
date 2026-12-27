#import "ProfileViewController.h"
#import "ApiService.h"
#import "Models.h"

@interface ProfileViewController ()
@property (strong, nonatomic) UITextField *userField;
@property (strong, nonatomic) UITextField *passField;
@property (strong, nonatomic) UIButton *loginBtn;
@property (strong, nonatomic) UILabel *infoLabel;
@property (strong, nonatomic) UIButton *logoutBtn;
@property (strong, nonatomic) UIButton *serverBtn;
@end

@implementation ProfileViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Профиль";
    self.view.backgroundColor = [UIColor whiteColor];
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    CGFloat w = self.view.bounds.size.width;

    self.userField = [[UITextField alloc] initWithFrame:CGRectMake(20, 24, w - 40, 38)];
    self.userField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.userField.borderStyle = UITextBorderStyleRoundedRect;
    self.userField.placeholder = @"Логин";
    self.userField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.userField.autocorrectionType = UITextAutocorrectionTypeNo;
    [self.view addSubview:self.userField];

    self.passField = [[UITextField alloc] initWithFrame:CGRectMake(20, 72, w - 40, 38)];
    self.passField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.passField.borderStyle = UITextBorderStyleRoundedRect;
    self.passField.placeholder = @"Пароль";
    self.passField.secureTextEntry = YES;
    [self.view addSubview:self.passField];

    self.loginBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    self.loginBtn.frame = CGRectMake(20, 124, w - 40, 40);
    self.loginBtn.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.loginBtn setTitle:@"Войти" forState:UIControlStateNormal];
    [self.loginBtn addTarget:self action:@selector(loginTap) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.loginBtn];

    self.infoLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 20, w - 40, 220)];
    self.infoLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.infoLabel.numberOfLines = 0;
    self.infoLabel.font = [UIFont systemFontOfSize:15];
    [self.view addSubview:self.infoLabel];

    self.logoutBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    self.logoutBtn.frame = CGRectMake(20, 250, w - 40, 40);
    self.logoutBtn.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.logoutBtn setTitle:@"Выйти из аккаунта" forState:UIControlStateNormal];
    [self.logoutBtn addTarget:self action:@selector(logoutTap) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.logoutBtn];

    self.serverBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    self.serverBtn.frame = CGRectMake(20, 304, w - 40, 36);
    self.serverBtn.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.serverBtn addTarget:self action:@selector(switchServerTap) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.serverBtn];

    [self updateUI];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self updateUI];
}

- (void)updateUI {
    BOOL loggedIn = [[ApiService sharedService] isLoggedIn];
    self.userField.hidden = loggedIn;
    self.passField.hidden = loggedIn;
    self.loginBtn.hidden = loggedIn;
    self.infoLabel.hidden = !loggedIn;
    self.logoutBtn.hidden = !loggedIn;

    NSString *srvTitle = [NSString stringWithFormat:@"Сервер: %@", [ApiService sharedService].baseUrl];
    [self.serverBtn setTitle:srvTitle forState:UIControlStateNormal];

    if (loggedIn) {
        self.infoLabel.text = @"Загрузка профиля...";
        [[ApiService sharedService] getProfileForUsername:nil completion:^(MICProfile *profile, NSString *errorMessage) {
            if (errorMessage) {
                self.infoLabel.text = [NSString stringWithFormat:@"Ошибка: %@", errorMessage];
                return;
            }
            self.infoLabel.text = [NSString stringWithFormat:@"Имя: %@\nСтатус: %@\nСообщений: %ld\nРепутация: %ld\nГород: %@\nРегистрация: %@",
                                   profile.name ?: [ApiService sharedService].savedUsername,
                                   profile.status ?: @"-",
                                   (long)profile.posts,
                                   (long)profile.rep,
                                   profile.location ?: @"-",
                                   [ApiService formatDate:profile.registered]];
        }];
    }
}

- (void)loginTap {
    [self.view endEditing:YES];
    NSString *u = self.userField.text ?: @"";
    NSString *p = self.passField.text ?: @"";
    if (u.length == 0 || p.length == 0) return;
    self.loginBtn.enabled = NO;
    [[ApiService sharedService] loginWithUsername:u password:p completion:^(BOOL success, NSString *errorMessage) {
        self.loginBtn.enabled = YES;
        if (!success) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка входа" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        [self updateUI];
    }];
}

- (void)logoutTap {
    [[ApiService sharedService] logout];
    [self updateUI];
}

- (void)switchServerTap {
    ApiService *api = [ApiService sharedService];
    api.baseUrl = [api.baseUrl isEqualToString:MICBaseUrlPrimary] ? MICBaseUrlSecondary : MICBaseUrlPrimary;
    [self updateUI];
}

@end