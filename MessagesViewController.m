#import "MessagesViewController.h"
#import "ApiService.h"
#import "ThemeManager.h"

@interface MICReplyVC : UIViewController
@property (copy, nonatomic) NSString *threadId;
@property (copy, nonatomic) NSString *defaultSubject;
@property (copy, nonatomic) void (^onSent)(void);
@property (strong, nonatomic) UITextView *bodyView;
@end

@implementation MICReplyVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Ответ в тему";
    ThemeManager *tm = [ThemeManager shared];
    self.view.backgroundColor = [tm backgroundColor];
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancelTap)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Отправить" style:UIBarButtonItemStyleDone target:self action:@selector(sendTap)];

    self.bodyView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.bodyView.font = [UIFont systemFontOfSize:15];
    self.bodyView.backgroundColor = [tm cellBackgroundColor];
    self.bodyView.textColor = [tm textColor];
    self.bodyView.layer.borderColor = [tm secondaryTextColor].CGColor;
    self.bodyView.layer.borderWidth = 1.0;
    [self.view addSubview:self.bodyView];
}
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat top = 10, bottom = 10, left = 10, right = 10;
    UIEdgeInsets ins = UIEdgeInsetsZero;
    SEL saSel = NSSelectorFromString(@"safeAreaInsets");
    if ([self.view respondsToSelector:saSel]) {
        NSMethodSignature *sig = [self.view methodSignatureForSelector:saSel];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setSelector:saSel];
        [inv setTarget:self.view];
        [inv invoke];
        [inv getReturnValue:&ins];
    }
    top += ins.top; bottom += ins.bottom; left += ins.left; right += ins.right;
    CGFloat maxH = self.view.bounds.size.height - top - bottom;
    self.bodyView.frame = CGRectMake(left, top, self.view.bounds.size.width - left - right, MIN(170.0, MAX(100.0, maxH)));
}
- (void)cancelTap {
    [self dismissViewControllerAnimated:YES completion:nil];
}
- (void)sendTap {
    NSString *msg = self.bodyView.text ?: @"";
    if (msg.length == 0) return;
    self.navigationItem.rightBarButtonItem.enabled = NO;
    [[ApiService sharedService] createMessageInThread:self.threadId subject:self.defaultSubject message:msg completion:^(BOOL success, NSString *errorMessage) {
        self.navigationItem.rightBarButtonItem.enabled = YES;
        if (!success) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        if (self.onSent) self.onSent();
        [self dismissViewControllerAnimated:YES completion:nil];
    }];
}
@end

@interface MessagesViewController ()
@property (strong, nonatomic) MICThread *thread;
@property (strong, nonatomic) NSArray *messages;
@property (assign, nonatomic) NSInteger start;
@property (assign, nonatomic) NSInteger total;
@property (strong, nonatomic) UILabel *pageLabel;
@end

@implementation MessagesViewController

- (instancetype)initWithThread:(MICThread *)thread {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _thread = thread;
        _start = 0;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.thread.subject;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Ответить" style:UIBarButtonItemStylePlain target:self action:@selector(replyTap)];

    UIView *footer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 48)];
    footer.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UIButton *prevBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    prevBtn.frame = CGRectMake(10, 8, 76, 32);
    [prevBtn setTitle:@"Назад" forState:UIControlStateNormal];
    [prevBtn addTarget:self action:@selector(prevPage) forControlEvents:UIControlEventTouchUpInside];
    [footer addSubview:prevBtn];

    self.pageLabel = [[UILabel alloc] initWithFrame:CGRectMake(92, 8, self.view.bounds.size.width - 184, 32)];
    self.pageLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.pageLabel.textAlignment = NSTextAlignmentCenter;
    self.pageLabel.font = [UIFont systemFontOfSize:13];
    [footer addSubview:self.pageLabel];

    UIButton *nextBtn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    nextBtn.frame = CGRectMake(self.view.bounds.size.width - 86, 8, 76, 32);
    nextBtn.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    [nextBtn setTitle:@"Вперёд" forState:UIControlStateNormal];
    [nextBtn addTarget:self action:@selector(nextPage) forControlEvents:UIControlEventTouchUpInside];
    [footer addSubview:nextBtn];

    self.tableView.tableFooterView = footer;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self loadPage];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    ThemeManager *tm = [ThemeManager shared];
    self.pageLabel.textColor = [tm textColor];
    [tm applyToTableView:self.tableView];
}

- (void)loadPage {
    [[ApiService sharedService] getMessagesForThread:self.thread.threadId start:self.start completion:^(MICMessagePage *page, NSString *errorMessage) {
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        self.messages = page.messages;
        self.total = page.total;
        NSInteger current = (self.start / 15) + 1;
        NSInteger pages = MAX(1, (self.total + 14) / 15);
        self.pageLabel.text = [NSString stringWithFormat:@"Стр. %ld / %ld", (long)current, (long)pages];
        [self.tableView reloadData];
        if (self.messages.count > 0) {
            [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:NO];
        }
    }];
}

- (void)prevPage {
    if (self.start >= 15) {
        self.start -= 15;
        [self loadPage];
    }
}

- (void)nextPage {
    if (self.start + 15 < self.total) {
        self.start += 15;
        [self loadPage];
    }
}

- (void)replyTap {
    if (![[ApiService sharedService] isLoggedIn]) {
        [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Войдите во вкладке Профиль, чтобы ответить" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
    MICReplyVC *vc = [[MICReplyVC alloc] init];
    vc.threadId = self.thread.threadId;
    vc.defaultSubject = [NSString stringWithFormat:@"Re: %@", self.thread.subject ?: @""];
    __weak typeof(self) weakSelf = self;
    vc.onSent = ^{ [weakSelf loadPage]; };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    [[ThemeManager shared] applyToNavigationController:nav];
    [self presentViewController:nav animated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.messages.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    MICMessage *m = self.messages[indexPath.row];
    CGFloat w = MAX(200.0, tableView.bounds.size.width - 36.0);
    CGSize sz = [m.body ?: @"" sizeWithFont:[UIFont systemFontOfSize:14] constrainedToSize:CGSizeMake(w, 10000) lineBreakMode:NSLineBreakByWordWrapping];
    return MAX(64.0, sz.height + 50.0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"MsgCell";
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

    MICMessage *m = self.messages[indexPath.row];
    cell.textLabel.text = [NSString stringWithFormat:@"#%ld %@ (%@)", (long)m.position, m.poster ?: @"", [ApiService formatDate:m.postTime]];
    cell.detailTextLabel.text = m.body ?: @"";
    return cell;
}

@end