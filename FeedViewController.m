#import "FeedViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThemeManager.h"
#import "MICSmileys.h"

@interface MICBlogDetailVC : UITableViewController <UIAlertViewDelegate>
@property (strong, nonatomic) MICFeedPost *post;
@property (strong, nonatomic) NSArray *comments;
@end

@implementation MICBlogDetailVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.post.title ?: @"Пост";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    UIBarButtonItem *cmtBtn = [[UIBarButtonItem alloc] initWithTitle:@"Ответить" style:UIBarButtonItemStylePlain target:self action:@selector(commentTap)];
    UIBarButtonItem *shareBtn = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAction target:self action:@selector(shareTap:)];
    self.navigationItem.rightBarButtonItems = @[cmtBtn, shareBtn];
    [[ThemeManager shared] applyToTableView:self.tableView];
    [self loadData];
}
- (void)loadData {
    if ([self.post.source isEqualToString:@"blog"]) {
        [[ApiService sharedService] getBlogPost:self.post.postId completion:^(MICFeedPost *p, NSString *err) {
            if (p && p.message.length > 0) { self.post.message = p.message; self.post.url = p.url ?: self.post.url; [self.tableView reloadData]; }
        }];
        [[ApiService sharedService] getBlogComments:self.post.postId completion:^(NSArray *comments, NSString *err) {
            if (comments) { self.comments = comments; [self.tableView reloadData]; }
        }];
    }
}
- (void)shareTap:(id)sender {
    NSString *urlStr = self.post.url.length > 0 ? self.post.url : @"http://myintcountry.ru";
    UIActivityViewController *avc = [[UIActivityViewController alloc] initWithActivityItems:@[self.post.title ?: @"Пост MIC", [NSURL URLWithString:urlStr]] applicationActivities:nil];
    if ([avc respondsToSelector:@selector(popoverPresentationController)] && avc.popoverPresentationController) avc.popoverPresentationController.barButtonItem = sender;
    [self presentViewController:avc animated:YES completion:nil];
}
- (void)commentTap {
    if (![[ApiService sharedService] isLoggedIn]) { [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Войдите во вкладке Профиль" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show]; return; }
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:@"Комментарий" message:@"Введите текст:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Отправить", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}
- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *txt = [alertView textFieldAtIndex:0].text ?: @"";
        if (txt.length == 0) return;
        [[ApiService sharedService] addBlogComment:self.post.postId message:txt completion:^(BOOL ok, NSString *err) {
            if (!ok) [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            else [self loadData];
        }];
    }
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return section == 0 ? (self.post.user ?: @"Пост") : @"Комментарии"; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return section == 0 ? 1 : self.comments.count; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *txt = (indexPath.section == 0) ? (self.post.message ?: @"") : (((MICBlogComment *)self.comments[indexPath.row]).message ?: @"");
    CGFloat w = MAX(200.0, tableView.bounds.size.width - 48.0);
    NSAttributedString *attr = [MICSmileys attributedStringForBBCode:txt font:[UIFont systemFontOfSize:14] textColor:[UIColor blackColor]];
    CGRect r = [attr boundingRectWithSize:CGSizeMake(w, 10000) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil];
    return MAX(64.0, ceil(r.size.height) + 52.0);
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [tm prepareMD3CardInCell:cell];
    cell.textLabel.textColor = [tm secondaryTextColor];
    cell.detailTextLabel.numberOfLines = 0;
    if (indexPath.section == 0) {
        cell.textLabel.text = [NSString stringWithFormat:@"%@ • %@", self.post.title ?: @"", [ApiService formatDate:self.post.createdAt]];
        cell.detailTextLabel.attributedText = [MICSmileys attributedStringForBBCode:self.post.message font:[UIFont systemFontOfSize:14] textColor:[tm textColor]];
    } else {
        MICBlogComment *c = self.comments[indexPath.row];
        cell.textLabel.text = [NSString stringWithFormat:@"%@ (%@)", c.user ?: @"", [ApiService formatDate:c.createdAt]];
        cell.detailTextLabel.attributedText = [MICSmileys attributedStringForBBCode:c.message font:[UIFont systemFontOfSize:14] textColor:[tm textColor]];
    }
    return cell;
}
@end

@interface MICGroupDetailVC : UITableViewController <UIAlertViewDelegate>
@property (strong, nonatomic) MICGroup *group;
@property (strong, nonatomic) NSArray *posts;
@end

@implementation MICGroupDetailVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.group.name;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    BOOL joined = (self.group.myRole.length > 0 && ![self.group.myRole isEqualToString:@"none"]);
    UIBarButtonItem *joinBtn = [[UIBarButtonItem alloc] initWithTitle:joined ? @"Выйти" : @"Вступить" style:UIBarButtonItemStylePlain target:self action:@selector(toggleJoin)];
    UIBarButtonItem *addBtn = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(addPostTap)];
    self.navigationItem.rightBarButtonItems = @[addBtn, joinBtn];
    [[ThemeManager shared] applyToTableView:self.tableView];
    [self loadPosts];
}
- (void)loadPosts { [[ApiService sharedService] getGroupPosts:self.group.groupId completion:^(NSArray *posts, NSString *err) { if (posts) { self.posts = posts; [self.tableView reloadData]; } }]; }
- (void)toggleJoin {
    BOOL joined = (self.group.myRole.length > 0 && ![self.group.myRole isEqualToString:@"none"]);
    [[ApiService sharedService] joinGroup:self.group.groupId join:!joined completion:^(BOOL ok, NSString *err) {
        if (ok) { self.group.myRole = joined ? @"" : @"member"; self.navigationItem.rightBarButtonItems[1].title = joined ? @"Вступить" : @"Выйти"; }
        else [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
    }];
}
- (void)addPostTap {
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:@"Новый пост в группу" message:@"Введите текст поста:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Опубликовать", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}
- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *txt = [alertView textFieldAtIndex:0].text ?: @"";
        if (txt.length == 0) return;
        [[ApiService sharedService] addGroupPost:self.group.groupId title:@"Пост" message:txt completion:^(BOOL ok, NSString *err) {
            if (ok) [self loadPosts];
            else [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        }];
    }
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.posts.count; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    MICFeedPost *p = self.posts[indexPath.row];
    CGFloat w = MAX(200.0, tableView.bounds.size.width - 48.0);
    NSAttributedString *attr = [MICSmileys attributedStringForBBCode:p.message font:[UIFont systemFontOfSize:14] textColor:[UIColor blackColor]];
    CGRect r = [attr boundingRectWithSize:CGSizeMake(w, 10000) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil];
    return MAX(64.0, ceil(r.size.height) + 52.0);
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [tm prepareMD3CardInCell:cell];
    cell.textLabel.textColor = [tm secondaryTextColor];
    cell.detailTextLabel.numberOfLines = 0;
    MICFeedPost *p = self.posts[indexPath.row];
    cell.textLabel.text = [NSString stringWithFormat:@"%@ (%@)", p.user ?: @"", [ApiService formatDate:p.createdAt]];
    cell.detailTextLabel.attributedText = [MICSmileys attributedStringForBBCode:p.message font:[UIFont systemFontOfSize:14] textColor:[tm textColor]];
    return cell;
}
@end

@interface FeedViewController () <UIAlertViewDelegate>
@property (strong, nonatomic) UISegmentedControl *seg;
@property (assign, nonatomic) NSInteger md3TabIndex;
@property (strong, nonatomic) NSArray *items;
@property (strong, nonatomic) UIButton *fab;
@end

@implementation FeedViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Лента";
    self.seg = [[UISegmentedControl alloc] initWithItems:@[@"Лента", @"Блоги", @"Группы"]];
    self.seg.selectedSegmentIndex = 0;
    [self.seg addTarget:self action:@selector(segChanged) forControlEvents:UIControlEventValueChanged];
    self.navigationItem.titleView = self.seg;

    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    if (NSClassFromString(@"UIRefreshControl")) {
        UIRefreshControl *rc = [[UIRefreshControl alloc] init];
        [rc addTarget:self action:@selector(loadData) forControlEvents:UIControlEventValueChanged];
        self.refreshControl = rc;
    }
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(loadData)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(newBlogTap)];

    self.fab = [[ThemeManager shared] makeFABWithTitle:@"+" target:self action:@selector(newBlogTap)];
    [self.tableView addSubview:self.fab];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self loadData];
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
        self.tableView.tableHeaderView = [tm makeMD3ChipsHeader:@[@"Лента", @"Блоги", @"Группы"] selectedIndex:self.md3TabIndex width:self.view.bounds.size.width target:self action:@selector(chipTap:)];
        self.navigationItem.titleView = nil;
    } else {
        self.tableView.tableHeaderView = nil;
        self.navigationItem.titleView = self.seg;
    }
    [tm applyToTableView:self.tableView];
    [tm layoutFAB:self.fab inTableView:self.tableView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView];
}

- (void)loadData {
    NSInteger idx = [ThemeManager shared].betaDesignEnabled ? self.md3TabIndex : self.seg.selectedSegmentIndex;
    if (idx == 2) {
        [[ApiService sharedService] getGroupsWithCompletion:^(NSArray *groups, NSString *err) {
            if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) [self.refreshControl endRefreshing];
            if (err.length > 0) [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            else { self.items = groups; [self.tableView reloadData]; }
        }];
    } else {
        NSString *tab = (idx == 1) ? @"blogs" : @"all";
        [[ApiService sharedService] getFeedTab:tab offset:0 completion:^(NSArray *posts, NSString *err) {
            if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) [self.refreshControl endRefreshing];
            if (err.length > 0) [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            else { self.items = posts; [self.tableView reloadData]; }
        }];
    }
}

- (void)newBlogTap {
    if (![[ApiService sharedService] isLoggedIn]) {
        [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Войдите во вкладке Профиль" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:@"Новая запись в блог" message:@"Введите заголовок и текст:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Опубликовать", nil];
    av.alertViewStyle = UIAlertViewStyleLoginAndPasswordInput;
    [av textFieldAtIndex:0].placeholder = @"Заголовок";
    [av textFieldAtIndex:1].placeholder = @"Текст записи";
    [av textFieldAtIndex:1].secureTextEntry = NO;
    [av show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *t = [alertView textFieldAtIndex:0].text ?: @"";
        NSString *m = [alertView textFieldAtIndex:1].text ?: @"";
        if (t.length == 0 || m.length == 0) return;
        [[ApiService sharedService] createBlogPostTitle:t message:m completion:^(BOOL ok, NSString *err) {
            if (ok) [self loadData];
            else [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        }];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.items.count; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return [ThemeManager shared].betaDesignEnabled ? 82.0 : 66.0; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"FeedCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"FeedCell"];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.textLabel.numberOfLines = 2;
        cell.textLabel.font = [UIFont systemFontOfSize:15];
    }
    id obj = self.items[indexPath.row];
    if ([obj isKindOfClass:[MICGroup class]]) {
        MICGroup *g = obj;
        [tm configureMD3Cell:cell title:g.name subtitle:[NSString stringWithFormat:@"Участников: %ld | %@", (long)g.members, g.groupDescription ?: @""] badge:@"Группа"];
    } else {
        MICFeedPost *p = obj;
        NSString *title = p.title.length > 0 ? p.title : (p.message ?: @"Запись");
        NSString *src = p.groupName.length > 0 ? p.groupName : ([p.source isEqualToString:@"blog"] ? @"Блог" : @"Группа");
        [tm configureMD3Cell:cell title:title subtitle:[NSString stringWithFormat:@"%@ • %@", p.user ?: @"", [ApiService formatDate:p.createdAt]] badge:src];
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
    if ([obj isKindOfClass:[MICGroup class]]) {
        MICGroupDetailVC *vc = [[MICGroupDetailVC alloc] initWithStyle:UITableViewStylePlain];
        vc.group = obj;
        [self.navigationController pushViewController:vc animated:YES];
    } else {
        MICBlogDetailVC *vc = [[MICBlogDetailVC alloc] initWithStyle:UITableViewStylePlain];
        vc.post = obj;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

@end