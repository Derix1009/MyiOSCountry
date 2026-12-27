#import "ApiService.h"

NSString *const MICBaseUrlPrimary = @"http://myintcountry.ru";
NSString *const MICBaseUrlSecondary = @"http://78.17.98.26:81";

static NSString *const kPrefBaseUrl = @"mic_base_url";
static NSString *const kPrefSessionId = @"mic_session_id";
static NSString *const kPrefUsername = @"mic_username";
static NSString *const kPrefPassword = @"mic_password";
static NSString *const kNeedAuthText = @"Требуется авторизация";

@interface MICSimpleXMLParser : NSObject <NSXMLParserDelegate>
@property (copy, nonatomic) void (^onStart)(NSString *tag);
@property (copy, nonatomic) void (^onEnd)(NSString *tag, NSString *text);
@property (strong, nonatomic) NSMutableString *buffer;
@end

@implementation MICSimpleXMLParser
- (void)parser:(NSXMLParser *)parser didStartElement:(NSString *)elementName namespaceURI:(NSString *)namespaceURI qualifiedName:(NSString *)qName attributes:(NSDictionary *)attributeDict {
    self.buffer = [NSMutableString string];
    if (self.onStart) self.onStart(elementName);
}
- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)string {
    [self.buffer appendString:string];
}
- (void)parser:(NSXMLParser *)parser didEndElement:(NSString *)elementName namespaceURI:(NSString *)namespaceURI qualifiedName:(NSString *)qName {
    NSString *trimmed = [self.buffer stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (self.onEnd) self.onEnd(elementName, trimmed ?: @"");
    self.buffer = nil;
}
@end

@interface ApiService ()
@property (copy, nonatomic, readwrite) NSString *sessionId;
@property (copy, nonatomic, readwrite) NSString *savedUsername;
@property (copy, nonatomic) NSString *savedPassword;
@end

@implementation ApiService

+ (instancetype)sharedService {
    static ApiService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ instance = [[ApiService alloc] init]; });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        NSString *savedUrl = [ud stringForKey:kPrefBaseUrl];
        _baseUrl = ([savedUrl isEqualToString:MICBaseUrlPrimary] || [savedUrl isEqualToString:MICBaseUrlSecondary]) ? savedUrl : MICBaseUrlPrimary;
        _sessionId = [ud stringForKey:kPrefSessionId];
        _savedUsername = [ud stringForKey:kPrefUsername];
        _savedPassword = [ud stringForKey:kPrefPassword];
    }
    return self;
}

- (void)setBaseUrl:(NSString *)baseUrl {
    if ([baseUrl isEqualToString:MICBaseUrlPrimary] || [baseUrl isEqualToString:MICBaseUrlSecondary]) {
        _baseUrl = [baseUrl copy];
        [[NSUserDefaults standardUserDefaults] setObject:_baseUrl forKey:kPrefBaseUrl];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (BOOL)isLoggedIn { return (self.sessionId.length > 0 && self.savedUsername.length > 0); }

- (void)logout {
    self.sessionId = nil; self.savedUsername = nil; self.savedPassword = nil;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud removeObjectForKey:kPrefSessionId];
    [ud removeObjectForKey:kPrefUsername];
    [ud removeObjectForKey:kPrefPassword];
    [ud synchronize];
}

- (void)saveSessionId:(NSString *)sid {
    if (sid.length > 0) {
        self.sessionId = sid;
        [[NSUserDefaults standardUserDefaults] setObject:sid forKey:kPrefSessionId];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

+ (NSString *)encodeBBCode:(NSString *)text {
    if (!text) return @"";
    NSMutableString *s = [text mutableCopy];
    [s replaceOccurrencesOfString:@"\r\n" withString:@"[br]" options:0 range:NSMakeRange(0, s.length)];
    [s replaceOccurrencesOfString:@"\n" withString:@"[br]" options:0 range:NSMakeRange(0, s.length)];
    [s replaceOccurrencesOfString:@"\r" withString:@"[br]" options:0 range:NSMakeRange(0, s.length)];
    return s;
}

+ (NSString *)decodeBBCode:(NSString *)text {
    if (!text) return @"";
    NSMutableString *s = [text mutableCopy];
    for (NSString *br in @[@"[br]", @"[BR]", @"[br /]", @"<br>", @"<br/>", @"<br />"]) {
        [s replaceOccurrencesOfString:br withString:@"\n" options:NSCaseInsensitiveSearch range:NSMakeRange(0, s.length)];
    }
    return s;
}

+ (NSString *)urlEncode:(NSString *)str {
    if (!str) return @"";
    CFStringRef encoded = CFURLCreateStringByAddingPercentEscapes(NULL, (__bridge CFStringRef)str, NULL, (CFStringRef)@"!*'();:@&=+$,/?%#[] ", kCFStringEncodingUTF8);
    return (__bridge_transfer NSString *)encoded;
}

+ (NSString *)escapeXML:(NSString *)str {
    if (!str) return @"";
    NSMutableString *res = [str mutableCopy];
    [res replaceOccurrencesOfString:@"&" withString:@"&amp;" options:0 range:NSMakeRange(0, res.length)];
    [res replaceOccurrencesOfString:@"<" withString:@"&lt;" options:0 range:NSMakeRange(0, res.length)];
    [res replaceOccurrencesOfString:@">" withString:@"&gt;" options:0 range:NSMakeRange(0, res.length)];
    [res replaceOccurrencesOfString:@"\"" withString:@"&quot;" options:0 range:NSMakeRange(0, res.length)];
    [res replaceOccurrencesOfString:@"'" withString:@"&apos;" options:0 range:NSMakeRange(0, res.length)];
    return res;
}

+ (NSDate *)parseDate:(NSString *)s {
    if (s.length == 0) return nil;
    if ([s rangeOfString:@"-"].location == NSNotFound && [s doubleValue] > 1000000000.0) {
        return [NSDate dateWithTimeIntervalSince1970:[s doubleValue]];
    }
    if (s.length < 19) return nil;
    int year = 0, month = 0, day = 0, hour = 0, minute = 0, second = 0;
    const char *cstr = [s UTF8String];
    if (sscanf(cstr, "%4d-%2d-%2d%*c%2d:%2d:%2d", &year, &month, &day, &hour, &minute, &second) < 6) return nil;
    NSInteger offsetSeconds = 0;
    if (s.length >= 25) {
        unichar sign = [s characterAtIndex:19];
        if (sign == '+' || sign == '-') {
            int offH = 0, offM = 0;
            if (sscanf(cstr + 20, "%2d:%2d", &offH, &offM) == 2) offsetSeconds = (offH * 3600 + offM * 60) * (sign == '-' ? -1 : 1);
        }
    }
    NSCalendar *cal = [[NSCalendar alloc] initWithCalendarIdentifier:NSGregorianCalendar];
    [cal setTimeZone:[NSTimeZone timeZoneForSecondsFromGMT:offsetSeconds]];
    NSDateComponents *comps = [[NSDateComponents alloc] init];
    comps.year = year; comps.month = month; comps.day = day;
    comps.hour = hour; comps.minute = minute; comps.second = second;
    return [cal dateFromComponents:comps];
}

+ (NSString *)formatDate:(NSDate *)date {
    if (!date) return @"";
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ fmt = [[NSDateFormatter alloc] init]; [fmt setDateFormat:@"dd.MM.yy HH:mm"]; });
    return [fmt stringFromDate:date];
}

- (NSData *)sendSyncRequestToEndpoint:(NSString *)endpoint method:(NSString *)method body:(NSString *)body error:(NSString **)outError {
    NSString *firstBase = self.baseUrl;
    NSString *secondBase = [firstBase isEqualToString:MICBaseUrlSecondary] ? MICBaseUrlPrimary : MICBaseUrlSecondary;

    for (int attempt = 0; attempt < 2; attempt++) {
        NSString *currentBase = (attempt == 0) ? firstBase : secondBase;
        NSURL *url = [NSURL URLWithString:[currentBase stringByAppendingString:endpoint]];
        NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:20.0];
        [req setHTTPMethod:method ?: @"GET"];
        [req setHTTPShouldHandleCookies:NO];
        [req setValue:@"DroidCountry/1.1" forHTTPHeaderField:@"User-Agent"];
        [req setValue:currentBase forHTTPHeaderField:@"Origin"];
        [req setValue:[currentBase stringByAppendingString:@"/"] forHTTPHeaderField:@"Referer"];
        if (self.sessionId.length > 0) {
            [req setValue:[NSString stringWithFormat:@"PHPSESSID=%@", self.sessionId] forHTTPHeaderField:@"Cookie"];
        }
        if (body.length > 0) {
            [req setValue:@"application/xml; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
            [req setHTTPBody:[body dataUsingEncoding:NSUTF8StringEncoding]];
        }
        NSURLResponse *urlResp = nil;
        NSError *connErr = nil;
        NSData *data = [NSURLConnection sendSynchronousRequest:req returningResponse:&urlResp error:&connErr];
        if (data && [urlResp isKindOfClass:[NSHTTPURLResponse class]]) {
            NSHTTPURLResponse *httpResp = (NSHTTPURLResponse *)urlResp;
            if (httpResp.statusCode >= 200 && httpResp.statusCode < 300) {
                NSDictionary *headers = [httpResp allHeaderFields];
                NSString *setCookie = headers[@"Set-Cookie"] ?: headers[@"set-cookie"];
                if (setCookie) {
                    NSRange r = [setCookie rangeOfString:@"PHPSESSID="];
                    if (r.location != NSNotFound) {
                        NSString *sub = [setCookie substringFromIndex:r.location + r.length];
                        NSRange semi = [sub rangeOfString:@";"];
                        NSString *sid = (semi.location != NSNotFound) ? [sub substringToIndex:semi.location] : sub;
                        [self saveSessionId:[sid stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]];
                    }
                }
                if (attempt == 1) self.baseUrl = currentBase;
                return data;
            } else {
                if (outError) *outError = [NSString stringWithFormat:@"Ошибка сервера: HTTP %ld", (long)httpResp.statusCode];
                return nil;
            }
        }
    }
    if (outError) *outError = @"Нет подключения к Интернету или сервер недоступен.";
    return nil;
}

- (BOOL)syncReAuth {
    if (self.savedUsername.length == 0 || self.savedPassword.length == 0) return NO;
    NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><username>%@</username><password>%@</password></request>",
                         [ApiService escapeXML:self.savedUsername], [ApiService escapeXML:self.savedPassword]];
    NSString *err = nil;
    NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=login" method:@"POST" body:xmlBody error:&err];
    if (!data) return NO;
    __block NSString *status = nil;
    MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
    helper.onEnd = ^(NSString *tag, NSString *text) { if ([tag isEqualToString:@"status"]) status = text; };
    NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
    parser.delegate = helper;
    [parser parse];
    return [status isEqualToString:@"success"];
}

- (void)runAsync:(void (^)(void))block {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), block);
}

- (void)loginWithUsername:(NSString *)username password:(NSString *)password completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><username>%@</username><password>%@</password></request>",
                             [ApiService escapeXML:username], [ApiService escapeXML:password]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=login" method:@"POST" body:xmlBody error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *status = nil, *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"status"]) status = text;
            else if ([tag isEqualToString:@"error"] && text.length > 0) apiErr = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
        parser.delegate = helper; [parser parse];
        if ([status isEqualToString:@"success"]) {
            self.savedUsername = username; self.savedPassword = password;
            NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
            [ud setObject:username forKey:kPrefUsername]; [ud setObject:password forKey:kPrefPassword];
            [ud synchronize];
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(YES, nil); });
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, apiErr ?: @"Неверный логин или пароль"); });
        }
    }];
}

- (void)getBoardsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=get_boards" method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *boards = [NSMutableArray array];
        __block MICBoard *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"board"]) current = [[MICBoard alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"board"] && current) { [boards addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.boardId = text;
            else if ([tag isEqualToString:@"category_name"]) current.categoryName = text;
            else if ([tag isEqualToString:@"category_order"]) current.categoryOrder = [text integerValue];
            else if ([tag isEqualToString:@"name"]) current.name = text;
            else if ([tag isEqualToString:@"description"]) current.boardDescription = text;
            else if ([tag isEqualToString:@"threads"]) current.threads = [text integerValue];
            else if ([tag isEqualToString:@"posts"]) current.posts = [text integerValue];
            else if ([tag isEqualToString:@"last_post_time"]) current.lastPostTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"last_poster"]) current.lastPoster = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(boards, nil); });
    }];
}

- (void)getThreadsForBoard:(NSString *)boardId start:(NSInteger)start completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=get_threads&board_id=%@&start=%ld", [ApiService urlEncode:boardId], (long)start];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *threads = [NSMutableArray array];
        __block MICThread *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"thread"]) current = [[MICThread alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"thread"] && current) { [threads addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.threadId = text;
            else if ([tag isEqualToString:@"subject"]) current.subject = text;
            else if ([tag isEqualToString:@"starter_name"]) current.starterName = text;
            else if ([tag isEqualToString:@"replies"]) current.replies = [text integerValue];
            else if ([tag isEqualToString:@"views"]) current.views = [text integerValue];
            else if ([tag isEqualToString:@"last_post_time"]) current.lastPostTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"locked"]) current.isLocked = [text isEqualToString:@"1"];
            else if ([tag isEqualToString:@"last_poster"]) current.lastPoster = text;
            else if ([tag isEqualToString:@"url"]) current.url = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(threads, nil); });
    }];
}

- (void)searchThreadsWithQuery:(NSString *)query completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=search&type=topic&query=%@", [ApiService urlEncode:query]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *threads = [NSMutableArray array];
        __block MICThread *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"result"]) current = [[MICThread alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"result"] && current) { if (current.threadId.length > 0) [threads addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"thread_id"] || [tag isEqualToString:@"id"]) { if (!current.threadId) current.threadId = text; }
            else if ([tag isEqualToString:@"subject"]) current.subject = text;
            else if ([tag isEqualToString:@"author"] || [tag isEqualToString:@"poster"]) current.starterName = text;
            else if ([tag isEqualToString:@"post_time"]) current.lastPostTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"url"]) current.url = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(threads, nil); });
    }];
}

- (void)getMessagesForThread:(NSString *)threadId start:(NSInteger)start completion:(void (^)(MICMessagePage *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=get_messages&thread_id=%@&start=%ld&limit=15", [ApiService urlEncode:threadId], (long)start];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *messages = [NSMutableArray array];
        __block NSInteger total = 0;
        __block MICMessage *current = nil;
        __block BOOL inAuthor = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) {
            if ([tag isEqualToString:@"message"]) current = [[MICMessage alloc] init];
            else if ([tag isEqualToString:@"author"]) inAuthor = YES;
        };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"author"]) { inAuthor = NO; return; }
            if ([tag isEqualToString:@"total"] && !current) { total = [text integerValue]; return; }
            if ([tag isEqualToString:@"message"] && current) { [messages addObject:current]; current = nil; return; }
            if (!current) return;
            if (inAuthor) {
                if ([tag isEqualToString:@"name"] || [tag isEqualToString:@"real_name"]) { if (!current.poster) current.poster = text; }
                else if ([tag isEqualToString:@"username"]) current.posterUsername = text;
                else if ([tag isEqualToString:@"reputation"]) current.posterRep = [text integerValue];
                else if ([tag isEqualToString:@"member_group"]) current.posterGroup = text;
                return;
            }
            if ([tag isEqualToString:@"id"]) current.msgId = text;
            else if ([tag isEqualToString:@"position"]) current.position = [text integerValue];
            else if ([tag isEqualToString:@"subject"]) current.subject = text;
            else if ([tag isEqualToString:@"name"]) current.poster = text;
            else if ([tag isEqualToString:@"reputation"]) current.posterRep = [text integerValue];
            else if ([tag isEqualToString:@"member_group"]) current.posterGroup = text;
            else if ([tag isEqualToString:@"post_time"]) current.postTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"body"]) current.body = [ApiService decodeBBCode:text];
            else if ([tag isEqualToString:@"url"]) current.url = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        MICMessagePage *page = [[MICMessagePage alloc] init]; page.messages = messages; page.total = total;
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(page, nil); });
    }];
}

- (void)createMessageInThread:(NSString *)threadId subject:(NSString *)subject message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *bbMsg = [ApiService encodeBBCode:message];
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><thread_id>%@</thread_id><subject>%@</subject><message>%@</message><icon>xx</icon><no_smiley>0</no_smiley></request>",
                             [ApiService escapeXML:threadId], [ApiService escapeXML:subject ?: @""], [ApiService escapeXML:bbMsg]];
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=create_message" method:@"POST" body:xmlBody error:&err];
            if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
            __block NSString *apiErr = nil; __block BOOL hasPos = NO;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) apiErr = text;
                else if ([tag isEqualToString:@"position"] || [tag isEqualToString:@"message_id"]) hasPos = YES;
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) continue;
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 && hasPos, apiErr ?: (hasPos ? nil : @"Не удалось отправить")); });
            return;
        }
    }];
}

- (void)deleteMessageWithId:(NSString *)msgId completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=delete_message&msg_id=%@", [ApiService urlEncode:msgId]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

- (void)createThreadInBoard:(NSString *)boardId subject:(NSString *)subject message:(NSString *)message completion:(void (^)(NSString *, NSString *))completion {
    [self runAsync:^{
        NSString *bbMsg = [ApiService encodeBBCode:message];
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><board_id>%@</board_id><subject>%@</subject><message>%@</message><icon>xx</icon><no_smiley>0</no_smiley></request>",
                             [ApiService escapeXML:boardId], [ApiService escapeXML:subject], [ApiService escapeXML:bbMsg]];
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=create_thread" method:@"POST" body:xmlBody error:&err];
            if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
            __block NSString *apiErr = nil, *tid = nil;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) apiErr = text;
                else if ([tag isEqualToString:@"thread_id"]) tid = text;
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) continue;
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? tid : nil, apiErr); });
            return;
        }
    }];
}

- (void)subscribeThread:(NSString *)threadId subscribe:(BOOL)subscribe completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *act = subscribe ? @"subscribe" : @"unsubscribe";
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=%@&thread_id=%@", act, [ApiService urlEncode:threadId]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

- (void)getProfileForUsername:(NSString *)username completion:(void (^)(MICProfile *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = username.length > 0 ? [NSString stringWithFormat:@"/api.php?action=get_profile&username=%@", [ApiService urlEncode:username]] : @"/api.php?action=get_profile";
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
            if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
            __block NSString *apiErr = nil;
            MICProfile *profile = [[MICProfile alloc] init];
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) apiErr = text;
                else if ([tag isEqualToString:@"username"]) profile.username = text;
                else if ([tag isEqualToString:@"real_name"]) profile.name = text;
                else if ([tag isEqualToString:@"email"]) profile.email = text;
                else if ([tag isEqualToString:@"posts"]) profile.posts = [text integerValue];
                else if ([tag isEqualToString:@"reputation"]) profile.rep = [text integerValue];
                else if ([tag isEqualToString:@"status"]) profile.status = text;
                else if ([tag isEqualToString:@"registered"]) profile.registered = [ApiService parseDate:text];
                else if ([tag isEqualToString:@"location"]) profile.location = text;
                else if ([tag isEqualToString:@"website_title"]) profile.websiteTitle = text;
                else if ([tag isEqualToString:@"website_url"]) profile.websiteUrl = text;
                else if ([tag isEqualToString:@"gender"]) profile.gender = text;
                else if ([tag isEqualToString:@"personal_text"]) profile.personalText = text;
                else if ([tag isEqualToString:@"signature"]) profile.signature = [ApiService decodeBBCode:text];
                else if ([tag isEqualToString:@"hide_email"]) profile.hideEmail = [text isEqualToString:@"1"];
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) continue;
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? profile : nil, apiErr); });
            return;
        }
    }];
}

- (void)editProfileWithFields:(NSDictionary *)fields completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSMutableString *xml = [NSMutableString stringWithString:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request>"];
        for (NSString *k in fields) {
            NSString *val = [k isEqualToString:@"signature"] ? [ApiService encodeBBCode:fields[k]] : fields[k];
            [xml appendFormat:@"<%@>%@</%@>", k, [ApiService escapeXML:val], k];
        }
        [xml appendString:@"</request>"];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=edit_profile" method:@"POST" body:xml error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

- (void)changePasswordOld:(NSString *)oldPass newPass:(NSString *)newPass completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xml = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><old_password>%@</old_password><new_password>%@</new_password><confirm_password>%@</confirm_password></request>",
                         [ApiService escapeXML:oldPass], [ApiService escapeXML:newPass], [ApiService escapeXML:newPass]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=change_password" method:@"POST" body:xml error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        if (ok) {
            self.savedPassword = newPass;
            [[NSUserDefaults standardUserDefaults] setObject:newPass forKey:kPrefPassword];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

- (void)voteUser:(NSString *)username type:(NSInteger)voteType comment:(NSString *)comment completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xml = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><username>%@</username><vote_type>%ld</vote_type><comment>%@</comment></request>",
                         [ApiService escapeXML:username], (long)voteType, [ApiService escapeXML:comment ?: @""]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=vote" method:@"POST" body:xml error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

- (void)getImDialogsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=get_im_dialogs" method:@"GET" body:nil error:&err];
            if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
            __block NSString *apiErr = nil;
            NSMutableArray *dialogs = [NSMutableArray array];
            __block MICImDialog *current = nil;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"dialog"]) current = [[MICImDialog alloc] init]; };
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
                if ([tag isEqualToString:@"dialog"] && current) { [dialogs addObject:current]; current = nil; return; }
                if (!current || text.length == 0) return;
                if ([tag isEqualToString:@"with_user"]) current.withUser = text;
                else if ([tag isEqualToString:@"last_subject"]) current.lastSubject = text;
                else if ([tag isEqualToString:@"last_body_preview"]) current.lastBodyPreview = [ApiService decodeBBCode:text];
                else if ([tag isEqualToString:@"last_time"]) current.lastTime = [ApiService parseDate:text];
                else if ([tag isEqualToString:@"unread_count"]) current.unreadCount = [text integerValue];
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) continue;
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? dialogs : nil, apiErr); });
            return;
        }
    }];
}

- (void)getImConversationWithUser:(NSString *)withUser beforeTimestamp:(long long)beforeTime limit:(NSInteger)limit completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = beforeTime > 0
            ? [NSString stringWithFormat:@"/api.php?action=get_im_conversation&with=%@&start=%lld&limit=%ld", [ApiService urlEncode:withUser], beforeTime, (long)limit]
            : [NSString stringWithFormat:@"/api.php?action=get_im_conversation&with=%@&limit=%ld", [ApiService urlEncode:withUser], (long)limit];
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
            if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
            __block NSString *apiErr = nil;
            NSMutableArray *messages = [NSMutableArray array];
            __block MICDM *current = nil;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"message"]) current = [[MICDM alloc] init]; };
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
                if ([tag isEqualToString:@"message"] && current) { [messages addObject:current]; current = nil; return; }
                if (!current) return;
                if ([tag isEqualToString:@"id"]) current.dmId = text;
                else if ([tag isEqualToString:@"from"]) current.fromUser = text;
                else if ([tag isEqualToString:@"to"]) current.toUser = text;
                else if ([tag isEqualToString:@"subject"]) current.subject = text;
                else if ([tag isEqualToString:@"body"]) current.body = [ApiService decodeBBCode:text];
                else if ([tag isEqualToString:@"time"]) current.time = [ApiService parseDate:text];
                else if ([tag isEqualToString:@"read"] || [tag isEqualToString:@"is_read"]) current.isRead = [text isEqualToString:@"1"];
                else if ([tag isEqualToString:@"mine"]) current.isMine = [text isEqualToString:@"1"];
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) continue;
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? messages : nil, apiErr); });
            return;
        }
    }];
}

- (void)sendImToUser:(NSString *)toUser subject:(NSString *)subject message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *bbMsg = [ApiService encodeBBCode:message];
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><to>%@</to><subject>%@</subject><message>%@</message></request>",
                             [ApiService escapeXML:toUser], [ApiService escapeXML:subject ?: @"Сообщение"], [ApiService escapeXML:bbMsg]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=send_im" method:@"POST" body:xmlBody error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block BOOL sent = NO; __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"sent"]) sent = YES; };
        helper.onEnd = ^(NSString *tag, NSString *text) { if ([tag isEqualToString:@"error"]) apiErr = text; };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(sent, apiErr ?: (sent ? nil : @"Не удалось отправить")); });
    }];
}

- (void)getImUnreadCountWithCompletion:(void (^)(NSInteger))completion {
    [self runAsync:^{
        if (![self isLoggedIn]) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(0); }); return; }
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=get_im_unread_count" method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(0); }); return; }
        __block NSInteger total = 0;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) { if ([tag isEqualToString:@"total"]) total = [text integerValue]; };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(total); });
    }];
}

- (void)getFeedTab:(NSString *)tab offset:(NSInteger)offset completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=get_feed&tab=%@&limit=20&offset=%ld", [ApiService urlEncode:tab ?: @"all"], (long)offset];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *posts = [NSMutableArray array];
        __block MICFeedPost *current = nil;
        __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"post"]) current = [[MICFeedPost alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
            if ([tag isEqualToString:@"post"] && current) { [posts addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.postId = [text integerValue];
            else if ([tag isEqualToString:@"source"]) current.source = text;
            else if ([tag isEqualToString:@"user"]) current.user = text;
            else if ([tag isEqualToString:@"title"]) current.title = text;
            else if ([tag isEqualToString:@"message"]) current.message = [ApiService decodeBBCode:text];
            else if ([tag isEqualToString:@"created_at"]) current.createdAt = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"views"]) current.views = [text integerValue];
            else if ([tag isEqualToString:@"comment_count"]) current.commentCount = [text integerValue];
            else if ([tag isEqualToString:@"group_name"]) current.groupName = text;
            else if ([tag isEqualToString:@"group_id"]) current.groupId = [text integerValue];
            else if ([tag isEqualToString:@"url"]) current.url = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? posts : nil, apiErr); });
    }];
}

- (void)getBlogPost:(NSInteger)postId completion:(void (^)(MICFeedPost *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=blog_get_post&post_id=%ld", (long)postId];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        __block MICFeedPost *post = [[MICFeedPost alloc] init];
        __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
            if ([tag isEqualToString:@"id"]) post.postId = [text integerValue];
            else if ([tag isEqualToString:@"title"]) post.title = text;
            else if ([tag isEqualToString:@"message"]) post.message = [ApiService decodeBBCode:text];
            else if ([tag isEqualToString:@"user"]) post.user = text;
            else if ([tag isEqualToString:@"created_at"]) post.createdAt = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"views"]) post.views = [text integerValue];
            else if ([tag isEqualToString:@"comment_count"]) post.commentCount = [text integerValue];
            else if ([tag isEqualToString:@"url"]) post.url = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? post : nil, apiErr); });
    }];
}

- (void)getBlogComments:(NSInteger)postId completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=blog_get_comments&post_id=%ld&limit=50", (long)postId];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *comments = [NSMutableArray array];
        __block MICBlogComment *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"comment"]) current = [[MICBlogComment alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"comment"] && current) { [comments addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.commentId = [text integerValue];
            else if ([tag isEqualToString:@"user"]) current.user = text;
            else if ([tag isEqualToString:@"message"]) current.message = [ApiService decodeBBCode:text];
            else if ([tag isEqualToString:@"created_at"]) current.createdAt = [ApiService parseDate:text];
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(comments, nil); });
    }];
}

- (void)addBlogComment:(NSInteger)postId message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xml = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><post_id>%ld</post_id><message>%@</message></request>",
                         (long)postId, [ApiService escapeXML:[ApiService encodeBBCode:message]]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=blog_add_comment" method:@"POST" body:xml error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"comment_id"] || [tag isEqualToString:@"status"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 && ok, apiErr); });
    }];
}

- (void)createBlogPostTitle:(NSString *)title message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xml = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><title>%@</title><message>%@</message></request>",
                         [ApiService escapeXML:title], [ApiService escapeXML:[ApiService encodeBBCode:message]]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=blog_create_post" method:@"POST" body:xml error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"post_id"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 && ok, apiErr); });
    }];
}

- (void)getGroupsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=group_list&limit=30" method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *groups = [NSMutableArray array];
        __block MICGroup *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"group"]) current = [[MICGroup alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"group"] && current) { [groups addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.groupId = [text integerValue];
            else if ([tag isEqualToString:@"name"]) current.name = text;
            else if ([tag isEqualToString:@"description"]) current.groupDescription = text;
            else if ([tag isEqualToString:@"owner"]) current.owner = text;
            else if ([tag isEqualToString:@"is_public"]) current.isPublic = [text isEqualToString:@"1"];
            else if ([tag isEqualToString:@"members"]) current.members = [text integerValue];
            else if ([tag isEqualToString:@"my_role"]) current.myRole = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(groups, nil); });
    }];
}

- (void)getGroupPosts:(NSInteger)groupId completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=group_post_list&id=%ld&limit=25", (long)groupId];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *posts = [NSMutableArray array];
        __block MICFeedPost *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"post"]) { current = [[MICFeedPost alloc] init]; current.source = @"group"; current.groupId = groupId; } };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"post"] && current) { [posts addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.postId = [text integerValue];
            else if ([tag isEqualToString:@"title"]) current.title = text;
            else if ([tag isEqualToString:@"message"] || [tag isEqualToString:@"body"]) current.message = [ApiService decodeBBCode:text];
            else if ([tag isEqualToString:@"user"] || [tag isEqualToString:@"author"]) current.user = text;
            else if ([tag isEqualToString:@"created_at"]) current.createdAt = [ApiService parseDate:text];
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(posts, nil); });
    }];
}

- (void)joinGroup:(NSInteger)groupId join:(BOOL)join completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=%@&id=%ld", join ? @"group_join" : @"group_leave", (long)groupId];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

- (void)addGroupPost:(NSInteger)groupId title:(NSString *)title message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xml = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><id>%ld</id><title>%@</title><message>%@</message></request>",
                         (long)groupId, [ApiService escapeXML:title ?: @""], [ApiService escapeXML:[ApiService encodeBBCode:message]]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=group_post_add" method:@"POST" body:xml error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"post_id"] || [tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 && ok, apiErr); });
    }];
}

- (void)getNotificationsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=get_notifications&only_unread=0&limit=30" method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *list = [NSMutableArray array];
        __block MICNotification *current = nil;
        __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"notification"]) current = [[MICNotification alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
            if ([tag isEqualToString:@"notification"] && current) { [list addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"unique_id"]) current.uniqueId = text;
            else if ([tag isEqualToString:@"source"]) current.source = text;
            else if ([tag isEqualToString:@"ref_id"] || [tag isEqualToString:@"post_id"]) { if (!current.refId) current.refId = text; }
            else if ([tag isEqualToString:@"title"] || [tag isEqualToString:@"subject"]) current.title = text;
            else if ([tag isEqualToString:@"from_user"]) current.fromUser = text;
            else if ([tag isEqualToString:@"event_time"]) current.eventTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"is_read"]) current.isRead = [text isEqualToString:@"1"];
            else if ([tag isEqualToString:@"url"]) current.url = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? list : nil, apiErr); });
    }];
}

- (void)markNotificationReadSource:(NSString *)source refId:(NSString *)refId completion:(void (^)(BOOL))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=mark_notification_read&source=%@&id=%@", [ApiService urlEncode:source], [ApiService urlEncode:refId]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(data != nil); });
    }];
}

- (void)getFriendsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=friends_get" method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *list = [NSMutableArray array];
        __block MICFriend *current = nil;
        __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"friend"] || [tag isEqualToString:@"user"]) current = [[MICFriend alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
            if (([tag isEqualToString:@"friend"] || [tag isEqualToString:@"user"]) && current) { [list addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"username"]) current.username = text;
            else if ([tag isEqualToString:@"real_name"]) current.realName = text;
            else if ([tag isEqualToString:@"online"] || [tag isEqualToString:@"is_online"]) current.isOnline = [text isEqualToString:@"1"];
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(apiErr.length == 0 ? list : nil, apiErr); });
    }];
}

- (void)getIncomingRequestsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=friends_incoming" method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); }); return; }
        NSMutableArray *list = [NSMutableArray array];
        __block MICFriend *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) { if ([tag isEqualToString:@"request"]) current = [[MICFriend alloc] init]; };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"request"] && current) { if (current.username.length > 0) [list addObject:current]; current = nil; return; }
            if (!current) return;
            if ([tag isEqualToString:@"username"] || [tag isEqualToString:@"from_user"]) current.username = text;
            else if ([tag isEqualToString:@"real_name"]) current.realName = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(list, nil); });
    }];
}

- (void)friendAction:(NSString *)action username:(NSString *)username completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *ep = [NSString stringWithFormat:@"/api.php?action=%@&username=%@", action, [ApiService urlEncode:username]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:ep method:@"GET" body:nil error:&err];
        if (!data) { dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); }); return; }
        __block NSString *apiErr = nil; __block BOOL ok = NO;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
            else if ([tag isEqualToString:@"success"]) ok = YES;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data]; parser.delegate = helper; [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(ok, apiErr); });
    }];
}

@end