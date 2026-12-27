#import "ThreadsViewController.h"
#import "ApiService.h"
#import "MessagesViewController.h"

@interface MICNewThreadVC : UIViewController
@property (copy, nonatomic) NSString *boardId;
@property (copy, nonatomic) void (^onCreated)(void);
@property (strong, nonatomic) UITextField *subjectField;
@property (strong, nonatomic) UITextView *bodyView;
@end

@implementation MICNewThreadVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Новая тема";
    self.view.backgroundColor = [UIColor whiteColor];
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancelTap)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Создать" style:UIBarButtonItemStyleDone target:self action:@selector(sendTap)];

    CGFloat w = self.view.bounds.size.width;
    self.subjectField = [[UITextField alloc] initWithFrame:CGRectMake(12, 12, w - 24, 36)];
    self.subjectField.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.subjectField.borderStyle = UITextBorderStyleRoundedRect;
    self.subjectField.placeholder = @"Заголовок темы";
    [self.view addSubview:self.subjectField];

    self.bodyView = [[UITextView alloc] initWithFrame:CGRectMake(12, 58, w - 24, 200)];
    self.bodyView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.bodyView.font = [UIFont systemFontOfSize:15];
    self.bodyView.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.bodyView.layer.borderWidth = 1.0;
    [self.view addSubview:self.bodyView];
}
- (void)cancelTap {
    [self dismissViewControllerAnimated:YES completion:nil];
}
- (void)sendTap {
    NSString *subj = self.subjectField.text ?: @"";
    NSString *msg = self.bodyView.text ?: @"";
    if (subj.length == 0 || msg.length == 0) {
        [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:@"Заполните заголовок и текст" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
    self.navigationItem.rightBarButtonItem.enabled = NO;
    [[ApiService sharedService] createThreadInBoard:self.boardId subject:subj message:msg completion:^(NSString *threadId, NSString *errorMessage) {
        self.navigationItem.rightBarButtonItem.enabled = YES;
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        if (self.onCreated) self.onCreated();
        [self dismissViewControllerAnimated:YES completion:nil];
    }];
}
@end

@interface ThreadsViewController ()
@property (strong, nonatomic) MICBoard *board;
@property (strong, nonatomic) NSMutableArray *threads;
@property (assign, nonatomic) BOOL hasMore;
@end

@implementation ThreadsViewController

- (instancetype)initWithBoard:(MICBoard *)board {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _board = board;
        _threads = [NSMutableArray array];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.board.name;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    if (NSClassFromString(@"UIRefreshControl")) {
        UIRefreshControl *rc = [[UIRefreshControl alloc] init];
        [rc addTarget:self action:@selector(reloadThreads) forControlEvents:UIControlEventValueChanged];
        self.refreshControl = rc;
    }
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(newThreadTap)];
    [self reloadThreads];
}

- (void)reloadThreads {
    [self loadFromStart:0];
}

- (void)loadFromStart:(NSInteger)start {
    [[ApiService sharedService] getThreadsForBoard:self.board.boardId start:start completion:^(NSArray *threads, NSString *errorMessage) {
        if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) {
            [self.refreshControl endRefreshing];
        }
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        if (start == 0) [self.threads removeAllObjects];
        [self.threads addObjectsFromArray:threads];
        self.hasMore = (threads.count >= 20);
        [self.tableView reloadData];
    }];
}

- (void)newThreadTap {
    if (![[ApiService sharedService] isLoggedIn]) {
        [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Войдите во вкладке Профиль, чтобы создать тему" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
    MICNewThreadVC *vc = [[MICNewThreadVC alloc] init];
    vc.boardId = self.board.boardId;
    __weak typeof(self) weakSelf = self;
    vc.onCreated = ^{ [weakSelf reloadThreads]; };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    [self presentViewController:nav animated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.threads.count + (self.hasMore ? 1 : 0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= (NSInteger)self.threads.count) {
        static NSString *moreId = @"MoreCell";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:moreId];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:moreId];
            cell.textLabel.textAlignment = NSTextAlignmentCenter;
            cell.textLabel.textColor = [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0];
        }
        cell.textLabel.text = @"Загрузить ещё...";
        return cell;
    }
    static NSString *cellId = @"ThreadCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    MICThread *t = self.threads[indexPath.row];
    cell.textLabel.text = t.isLocked ? [NSString stringWithFormat:@"[Закрыто] %@", t.subject] : t.subject;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ | Ответов: %ld | %@", t.starterName ?: @"", (long)t.replies, [ApiService formatDate:t.lastPostTime]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= (NSInteger)self.threads.count) {
        [self loadFromStart:self.threads.count];
        return;
    }
    MICThread *t = self.threads[indexPath.row];
    MessagesViewController *vc = [[MessagesViewController alloc] initWithThread:t];
    [self.navigationController pushViewController:vc animated:YES];
}

@end