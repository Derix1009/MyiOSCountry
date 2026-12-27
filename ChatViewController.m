#import "ChatViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThemeManager.h"

@interface ChatViewController () <UIAlertViewDelegate>
@property (copy, nonatomic) NSString *withUser;
@property (strong, nonatomic) NSArray *messages;
@end

@implementation ChatViewController

- (instancetype)initWithUser:(NSString *)withUser {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _withUser = [withUser copy];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.withUser;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    UIBarButtonItem *sendBtn = [[UIBarButtonItem alloc] initWithTitle:@"Написать" style:UIBarButtonItemStyleDone target:self action:@selector(sendTap)];
    UIBarButtonItem *refBtn = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(loadChat)];
    self.navigationItem.rightBarButtonItems = @[sendBtn, refBtn];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self loadChat];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (void)loadChat {
    [[ApiService sharedService] getImConversationWithUser:self.withUser start:0 limit:50 completion:^(NSArray *messages, NSInteger total, NSString *errorMessage) {
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        self.messages = messages;
        [self.tableView reloadData];
    }];
}

- (void)sendTap {
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:self.withUser message:@"Введите сообщение:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Отправить", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *text = [alertView textFieldAtIndex:0].text ?: @"";
        if (text.length == 0) return;
        [[ApiService sharedService] sendImToUser:self.withUser subject:@"Сообщение" message:text completion:^(BOOL success, NSString *errorMessage) {
            if (!success) {
                [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
                return;
            }
            [self loadChat];
        }];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.messages.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    MICDM *dm = self.messages[indexPath.row];
    CGFloat w = MAX(200.0, tableView.bounds.size.width - 36.0);
    CGSize sz = [dm.body ?: @"" sizeWithFont:[UIFont systemFontOfSize:14] constrainedToSize:CGSizeMake(w, 10000) lineBreakMode:NSLineBreakByWordWrapping];
    return MAX(54.0, sz.height + 42.0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"DMCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.textLabel.font = [UIFont boldSystemFontOfSize:13];
        cell.detailTextLabel.font = [UIFont systemFontOfSize:14];
        cell.detailTextLabel.numberOfLines = 0;
    }
    ThemeManager *tm = [ThemeManager shared];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm secondaryTextColor];
    cell.detailTextLabel.textColor = [tm textColor];

    MICDM *dm = self.messages[indexPath.row];
    cell.textLabel.text = [NSString stringWithFormat:@"%@ (%@)", dm.isMine ? @"Вы" : (dm.fromUser ?: self.withUser), [ApiService formatDate:dm.time]];
    cell.detailTextLabel.text = dm.body ?: @"";
    return cell;
}

@end