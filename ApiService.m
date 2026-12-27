#import "ApiService.h"

NSString *const MICBaseUrlPrimary = @"http://myintcountry.ru";
NSString *const MICBaseUrlSecondary = @"http://78.17.98.26:81";

static NSString *const kPrefBaseUrl = @"mic_base_url";
static NSString *const kPrefSessionId = @"mic_session_id";
static NSString *const kPrefCsrfToken = @"mic_csrf_token";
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
@property (copy, nonatomic) NSString *csrfToken;
@property (copy, nonatomic, readwrite) NSString *savedUsername;
@property (copy, nonatomic) NSString *savedPassword;
@end

@implementation ApiService

+ (instancetype)sharedService {
    static ApiService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ApiService alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        NSString *savedUrl = [ud stringForKey:kPrefBaseUrl];
        if ([savedUrl isEqualToString:MICBaseUrlPrimary] || [savedUrl isEqualToString:MICBaseUrlSecondary]) {
            _baseUrl = savedUrl;
        } else {
            _baseUrl = MICBaseUrlPrimary;
        }
        _sessionId = [ud stringForKey:kPrefSessionId];
        _csrfToken = [ud stringForKey:kPrefCsrfToken];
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

- (BOOL)isLoggedIn {
    return (self.sessionId.length > 0 && self.savedUsername.length > 0);
}

- (void)logout {
    self.sessionId = nil;
    self.csrfToken = nil;
    self.savedUsername = nil;
    self.savedPassword = nil;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud removeObjectForKey:kPrefSessionId];
    [ud removeObjectForKey:kPrefCsrfToken];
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

- (void)saveCsrfToken:(NSString *)tok {
    if (tok.length > 0) {
        self.csrfToken = tok;
        [[NSUserDefaults standardUserDefaults] setObject:tok forKey:kPrefCsrfToken];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

+ (NSString *)urlEncode:(NSString *)str {
    if (!str) return @"";
    CFStringRef encoded = CFURLCreateStringByAddingPercentEscapes(
        NULL,
        (__bridge CFStringRef)str,
        NULL,
        (CFStringRef)@"!*'();:@&=+$,/?%#[] ",
        kCFStringEncodingUTF8
    );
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
    if (s.length < 19) return nil;
    int year = 0, month = 0, day = 0, hour = 0, minute = 0, second = 0;
    const char *cstr = [s UTF8String];
    if (sscanf(cstr, "%4d-%2d-%2d%*c%2d:%2d:%2d", &year, &month, &day, &hour, &minute, &second) < 6) {
        return nil;
    }
    NSInteger offsetSeconds = 0;
    if (s.length >= 25) {
        unichar sign = [s characterAtIndex:19];
        if (sign == '+' || sign == '-') {
            int offH = 0, offM = 0;
            if (sscanf(cstr + 20, "%2d:%2d", &offH, &offM) == 2) {
                offsetSeconds = (offH * 3600 + offM * 60) * (sign == '-' ? -1 : 1);
            }
        }
    }
    NSCalendar *cal = [[NSCalendar alloc] initWithCalendarIdentifier:NSGregorianCalendar];
    [cal setTimeZone:[NSTimeZone timeZoneForSecondsFromGMT:offsetSeconds]];
    NSDateComponents *comps = [[NSDateComponents alloc] init];
    comps.year = year;
    comps.month = month;
    comps.day = day;
    comps.hour = hour;
    comps.minute = minute;
    comps.second = second;
    return [cal dateFromComponents:comps];
}

+ (NSString *)formatDate:(NSDate *)date {
    if (!date) return @"";
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [[NSDateFormatter alloc] init];
        [fmt setDateFormat:@"dd.MM.yy HH:mm"];
    });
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
        [req setValue:@"DroidCountry/1.0" forHTTPHeaderField:@"User-Agent"];
        [req setValue:currentBase forHTTPHeaderField:@"Origin"];
        [req setValue:[currentBase stringByAppendingString:@"/"] forHTTPHeaderField:@"Referer"];

        if (self.sessionId.length > 0) {
            NSMutableString *cookieVal = [NSMutableString stringWithFormat:@"PHPSESSID=%@", self.sessionId];
            if (self.csrfToken.length > 0) {
                [cookieVal appendFormat:@"; csrf_token=%@", self.csrfToken];
            }
            [req setValue:cookieVal forHTTPHeaderField:@"Cookie"];
        }
        if (self.csrfToken.length > 0) {
            [req setValue:self.csrfToken forHTTPHeaderField:@"X-CSRF-Token"];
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
                    NSRange rc = [setCookie rangeOfString:@"csrf_token="];
                    if (rc.location != NSNotFound) {
                        NSString *sub = [setCookie substringFromIndex:rc.location + rc.length];
                        NSRange semi = [sub rangeOfString:@";"];
                        NSString *tok = (semi.location != NSNotFound) ? [sub substringToIndex:semi.location] : sub;
                        [self saveCsrfToken:[tok stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]];
                    }
                }
                NSString *hdrTok = headers[@"X-CSRF-Token"] ?: headers[@"x-csrf-token"];
                if (hdrTok.length > 0) [self saveCsrfToken:hdrTok];
                if (attempt == 1) {
                    self.baseUrl = currentBase;
                }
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
    __block NSString *sid = nil;
    __block NSString *tok = nil;
    MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
    helper.onEnd = ^(NSString *tag, NSString *text) {
        if ([tag isEqualToString:@"status"]) status = text;
        else if ([tag isEqualToString:@"session_id"] && text.length > 0) sid = text;
        else if (([tag isEqualToString:@"csrf_token"] || [tag isEqualToString:@"token"]) && text.length > 0) tok = text;
    };
    NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
    parser.delegate = helper;
    [parser parse];
    if (sid.length > 0) [self saveSessionId:sid];
    if (tok.length > 0) [self saveCsrfToken:tok];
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
        if (!data) {
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); });
            return;
        }
        __block NSString *status = nil;
        __block NSString *sid = nil;
        __block NSString *tok = nil;
        __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"status"]) status = text;
            else if ([tag isEqualToString:@"session_id"] && text.length > 0) sid = text;
            else if (([tag isEqualToString:@"csrf_token"] || [tag isEqualToString:@"token"]) && text.length > 0) tok = text;
            else if ([tag isEqualToString:@"error"] && text.length > 0) apiErr = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
        parser.delegate = helper;
        [parser parse];

        if ([status isEqualToString:@"success"]) {
            if (sid.length > 0) [self saveSessionId:sid];
            if (tok.length > 0) [self saveCsrfToken:tok];
            self.savedUsername = username;
            self.savedPassword = password;
            NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
            [ud setObject:username forKey:kPrefUsername];
            [ud setObject:password forKey:kPrefPassword];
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
        if (!data) {
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); });
            return;
        }
        NSMutableArray *boards = [NSMutableArray array];
        __block MICBoard *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) {
            if ([tag isEqualToString:@"board"]) current = [[MICBoard alloc] init];
        };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"board"] && current) {
                [boards addObject:current];
                current = nil;
                return;
            }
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
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
        parser.delegate = helper;
        [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(boards, nil); });
    }];
}

- (void)getThreadsForBoard:(NSString *)boardId start:(NSInteger)start completion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        NSString *endpoint = [NSString stringWithFormat:@"/api.php?action=get_threads&board_id=%@&start=%ld", [ApiService urlEncode:boardId], (long)start];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:endpoint method:@"GET" body:nil error:&err];
        if (!data) {
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); });
            return;
        }
        NSMutableArray *threads = [NSMutableArray array];
        __block MICThread *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) {
            if ([tag isEqualToString:@"thread"]) current = [[MICThread alloc] init];
        };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"thread"] && current) {
                [threads addObject:current];
                current = nil;
                return;
            }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.threadId = text;
            else if ([tag isEqualToString:@"subject"]) current.subject = text;
            else if ([tag isEqualToString:@"starter_name"]) current.starterName = text;
            else if ([tag isEqualToString:@"replies"]) current.replies = [text integerValue];
            else if ([tag isEqualToString:@"views"]) current.views = [text integerValue];
            else if ([tag isEqualToString:@"last_post_time"]) current.lastPostTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"icon"]) current.icon = text;
            else if ([tag isEqualToString:@"locked"]) current.isLocked = [text isEqualToString:@"1"];
            else if ([tag isEqualToString:@"last_poster"]) current.lastPoster = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
        parser.delegate = helper;
        [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(threads, nil); });
    }];
}

- (void)getMessagesForThread:(NSString *)threadId start:(NSInteger)start completion:(void (^)(MICMessagePage *, NSString *))completion {
    [self runAsync:^{
        NSString *endpoint = [NSString stringWithFormat:@"/api.php?action=get_messages&thread_id=%@&start=%ld&limit=15", [ApiService urlEncode:threadId], (long)start];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:endpoint method:@"GET" body:nil error:&err];
        if (!data) {
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); });
            return;
        }
        NSMutableArray *messages = [NSMutableArray array];
        __block NSInteger total = 0;
        __block MICMessage *current = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) {
            if ([tag isEqualToString:@"message"]) current = [[MICMessage alloc] init];
        };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"total"] && !current) {
                total = [text integerValue];
                return;
            }
            if ([tag isEqualToString:@"message"] && current) {
                [messages addObject:current];
                current = nil;
                return;
            }
            if (!current) return;
            if ([tag isEqualToString:@"id"]) current.msgId = text;
            else if ([tag isEqualToString:@"position"]) current.position = [text integerValue];
            else if ([tag isEqualToString:@"subject"]) current.subject = text;
            else if ([tag isEqualToString:@"name"]) current.poster = text;
            else if ([tag isEqualToString:@"reputation"]) current.posterRep = [text integerValue];
            else if ([tag isEqualToString:@"member_group"]) current.posterGroup = text;
            else if ([tag isEqualToString:@"status"] && current.posterGroup.length == 0) current.posterGroup = text;
            else if ([tag isEqualToString:@"post_time"]) current.postTime = [ApiService parseDate:text];
            else if ([tag isEqualToString:@"icon"]) current.icon = text;
            else if ([tag isEqualToString:@"body"]) current.body = text;
            else if ([tag isEqualToString:@"avatar"]) current.avatar = text;
            else if ([tag isEqualToString:@"avatar_url"]) current.avatarUrl = text;
            else if ([tag isEqualToString:@"no_smiley"]) current.noSmiley = [text isEqualToString:@"1"];
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
        parser.delegate = helper;
        [parser parse];
        MICMessagePage *page = [[MICMessagePage alloc] init];
        page.messages = messages;
        page.total = total;
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(page, nil); });
    }];
}

- (void)createMessageInThread:(NSString *)threadId subject:(NSString *)subject message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *tokTag = self.csrfToken.length > 0 ? [NSString stringWithFormat:@"<csrf_token>%@</csrf_token>", [ApiService escapeXML:self.csrfToken]] : @"";
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><thread_id>%@</thread_id><subject>%@</subject><message>%@</message><icon>xx</icon><no_smiley>0</no_smiley>%@</request>",
                             [ApiService escapeXML:threadId], [ApiService escapeXML:subject ?: @""], [ApiService escapeXML:message], tokTag];
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=create_message" method:@"POST" body:xmlBody error:&err];
            if (!data) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); });
                return;
            }
            __block NSString *apiErr = nil;
            __block BOOL hasPos = NO;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) apiErr = text;
                else if ([tag isEqualToString:@"position"]) hasPos = YES;
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
            parser.delegate = helper;
            [parser parse];

            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) {
                continue;
            }
            if (apiErr.length > 0) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, apiErr); });
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(hasPos, hasPos ? nil : @"Не удалось отправить сообщение"); });
            return;
        }
    }];
}

- (void)createThreadInBoard:(NSString *)boardId subject:(NSString *)subject message:(NSString *)message completion:(void (^)(NSString *, NSString *))completion {
    [self runAsync:^{
        NSString *tokTag = self.csrfToken.length > 0 ? [NSString stringWithFormat:@"<csrf_token>%@</csrf_token>", [ApiService escapeXML:self.csrfToken]] : @"";
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><board_id>%@</board_id><subject>%@</subject><message>%@</message><icon>xx</icon><no_smiley>0</no_smiley>%@</request>",
                             [ApiService escapeXML:boardId], [ApiService escapeXML:subject], [ApiService escapeXML:message], tokTag];
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=create_thread" method:@"POST" body:xmlBody error:&err];
            if (!data) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); });
                return;
            }
            __block NSString *apiErr = nil;
            __block NSString *tid = nil;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) apiErr = text;
                else if ([tag isEqualToString:@"thread_id"]) tid = text;
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
            parser.delegate = helper;
            [parser parse];

            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) {
                continue;
            }
            if (apiErr.length > 0) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, apiErr); });
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(tid, tid ? nil : @"Не удалось создать тему"); });
            return;
        }
    }];
}

- (void)getProfileForUsername:(NSString *)username completion:(void (^)(MICProfile *, NSString *))completion {
    [self runAsync:^{
        NSString *endpoint = username.length > 0
            ? [NSString stringWithFormat:@"/api.php?action=get_profile&username=%@", [ApiService urlEncode:username]]
            : @"/api.php?action=get_profile";
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:endpoint method:@"GET" body:nil error:&err];
            if (!data) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); });
                return;
            }
            __block NSString *apiErr = nil;
            MICProfile *profile = [[MICProfile alloc] init];
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) apiErr = text;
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
                else if ([tag isEqualToString:@"signature"]) profile.signature = text;
                else if ([tag isEqualToString:@"avatar"]) profile.avatar = text;
                else if ([tag isEqualToString:@"avatar_url"]) profile.avatarUrl = text;
                else if ([tag isEqualToString:@"hide_email"]) profile.hideEmail = [text isEqualToString:@"1"];
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
            parser.delegate = helper;
            [parser parse];

            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) {
                continue;
            }
            if (apiErr.length > 0) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, apiErr); });
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(profile, nil); });
            return;
        }
    }];
}

- (void)getImDialogsWithCompletion:(void (^)(NSArray *, NSString *))completion {
    [self runAsync:^{
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=get_im_dialogs" method:@"GET" body:nil error:&err];
            if (!data) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, err); });
                return;
            }
            __block NSString *apiErr = nil;
            NSMutableArray *dialogs = [NSMutableArray array];
            __block MICImDialog *current = nil;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onStart = ^(NSString *tag) {
                if ([tag isEqualToString:@"dialog"]) current = [[MICImDialog alloc] init];
            };
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
                if ([tag isEqualToString:@"dialog"] && current) {
                    [dialogs addObject:current];
                    current = nil;
                    return;
                }
                if (!current || text.length == 0) return;
                if ([tag isEqualToString:@"with_user"]) current.withUser = text;
                else if ([tag isEqualToString:@"last_subject"]) current.lastSubject = text;
                else if ([tag isEqualToString:@"last_body_preview"]) current.lastBodyPreview = text;
                else if ([tag isEqualToString:@"last_time"]) current.lastTime = [ApiService parseDate:text];
                else if ([tag isEqualToString:@"unread_count"]) current.unreadCount = [text integerValue];
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
            parser.delegate = helper;
            [parser parse];

            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) {
                continue;
            }
            if (apiErr.length > 0) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, apiErr); });
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(dialogs, nil); });
            return;
        }
    }];
}

- (void)getImConversationWithUser:(NSString *)withUser start:(NSInteger)start limit:(NSInteger)limit completion:(void (^)(NSArray *, NSInteger, NSString *))completion {
    [self runAsync:^{
        NSString *endpoint = [NSString stringWithFormat:@"/api.php?action=get_im_conversation&with=%@&start=%ld&limit=%ld",
                              [ApiService urlEncode:withUser], (long)start, (long)limit];
        for (int retry = 0; retry < 2; retry++) {
            NSString *err = nil;
            NSData *data = [self sendSyncRequestToEndpoint:endpoint method:@"GET" body:nil error:&err];
            if (!data) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, 0, err); });
                return;
            }
            __block NSString *apiErr = nil;
            __block NSInteger total = 0;
            NSMutableArray *messages = [NSMutableArray array];
            __block MICDM *current = nil;
            MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
            helper.onStart = ^(NSString *tag) {
                if ([tag isEqualToString:@"message"]) current = [[MICDM alloc] init];
            };
            helper.onEnd = ^(NSString *tag, NSString *text) {
                if ([tag isEqualToString:@"error"]) { apiErr = text; return; }
                if ([tag isEqualToString:@"message"] && current) {
                    [messages addObject:current];
                    current = nil;
                    return;
                }
                if (!current) {
                    if ([tag isEqualToString:@"total_messages"]) total = [text integerValue];
                    return;
                }
                if ([tag isEqualToString:@"id"]) current.dmId = text;
                else if ([tag isEqualToString:@"from"]) current.fromUser = text;
                else if ([tag isEqualToString:@"to"]) current.toUser = text;
                else if ([tag isEqualToString:@"subject"]) current.subject = text;
                else if ([tag isEqualToString:@"body"]) current.body = text;
                else if ([tag isEqualToString:@"time"]) current.time = [NSDate dateWithTimeIntervalSince1970:[text doubleValue]];
                else if ([tag isEqualToString:@"read"] || [tag isEqualToString:@"is_read"]) current.isRead = [text isEqualToString:@"1"];
                else if ([tag isEqualToString:@"mine"]) current.isMine = [text isEqualToString:@"1"];
            };
            NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
            parser.delegate = helper;
            [parser parse];

            if ([apiErr isEqualToString:kNeedAuthText] && retry == 0 && [self syncReAuth]) {
                continue;
            }
            if (apiErr.length > 0) {
                dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(nil, 0, apiErr); });
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(messages, total, nil); });
            return;
        }
    }];
}

- (void)sendImToUser:(NSString *)toUser subject:(NSString *)subject message:(NSString *)message completion:(void (^)(BOOL, NSString *))completion {
    [self runAsync:^{
        NSString *xmlBody = [NSString stringWithFormat:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?><request><to>%@</to><subject>%@</subject><message>%@</message></request>",
                             [ApiService escapeXML:toUser], [ApiService escapeXML:subject ?: @"Сообщение"], [ApiService escapeXML:message]];
        NSString *err = nil;
        NSData *data = [self sendSyncRequestToEndpoint:@"/api.php?action=send_im" method:@"POST" body:xmlBody error:&err];
        if (!data) {
            dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(NO, err); });
            return;
        }
        __block BOOL sent = NO;
        __block NSString *apiErr = nil;
        MICSimpleXMLParser *helper = [[MICSimpleXMLParser alloc] init];
        helper.onStart = ^(NSString *tag) {
            if ([tag isEqualToString:@"sent"]) sent = YES;
        };
        helper.onEnd = ^(NSString *tag, NSString *text) {
            if ([tag isEqualToString:@"error"]) apiErr = text;
        };
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:data];
        parser.delegate = helper;
        [parser parse];
        dispatch_async(dispatch_get_main_queue(), ^{ if (completion) completion(sent, apiErr ?: (sent ? nil : @"Не удалось отправить")); });
    }];
}

@end