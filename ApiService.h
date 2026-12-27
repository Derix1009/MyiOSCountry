#import <Foundation/Foundation.h>
#import "Models.h"

extern NSString *const MICBaseUrlPrimary;
extern NSString *const MICBaseUrlSecondary;

@interface ApiService : NSObject

+ (instancetype)sharedService;

@property (copy, nonatomic) NSString *baseUrl;
@property (copy, nonatomic, readonly) NSString *sessionId;
@property (copy, nonatomic, readonly) NSString *savedUsername;
@property (assign, nonatomic, readonly) BOOL isLoggedIn;

- (void)logout;
+ (NSString *)formatDate:(NSDate *)date;
+ (NSString *)encodeBBCode:(NSString *)text;
+ (NSString *)decodeBBCode:(NSString *)text;

- (void)loginWithUsername:(NSString *)username password:(NSString *)password completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)getBoardsWithCompletion:(void (^)(NSArray *boards, NSString *errorMessage))completion;
- (void)getThreadsForBoard:(NSString *)boardId start:(NSInteger)start completion:(void (^)(NSArray *threads, NSString *errorMessage))completion;
- (void)searchThreadsWithQuery:(NSString *)query completion:(void (^)(NSArray *threads, NSString *errorMessage))completion;
- (void)getMessagesForThread:(NSString *)threadId start:(NSInteger)start completion:(void (^)(MICMessagePage *page, NSString *errorMessage))completion;
- (void)createMessageInThread:(NSString *)threadId subject:(NSString *)subject message:(NSString *)message completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)deleteMessageWithId:(NSString *)msgId completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)createThreadInBoard:(NSString *)boardId subject:(NSString *)subject message:(NSString *)message completion:(void (^)(NSString *threadId, NSString *errorMessage))completion;
- (void)subscribeThread:(NSString *)threadId subscribe:(BOOL)subscribe completion:(void (^)(BOOL success, NSString *errorMessage))completion;

- (void)getProfileForUsername:(NSString *)username completion:(void (^)(MICProfile *profile, NSString *errorMessage))completion;
- (void)editProfileWithFields:(NSDictionary *)fields completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)changePasswordOld:(NSString *)oldPass newPass:(NSString *)newPass completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)voteUser:(NSString *)username type:(NSInteger)voteType comment:(NSString *)comment completion:(void (^)(BOOL success, NSString *errorMessage))completion;

- (void)getImDialogsWithCompletion:(void (^)(NSArray *dialogs, NSString *errorMessage))completion;
- (void)getImConversationWithUser:(NSString *)withUser beforeTimestamp:(long long)beforeTime limit:(NSInteger)limit completion:(void (^)(NSArray *messages, NSString *errorMessage))completion;
- (void)sendImToUser:(NSString *)toUser subject:(NSString *)subject message:(NSString *)message completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)getImUnreadCountWithCompletion:(void (^)(NSInteger total))completion;

- (void)getFeedTab:(NSString *)tab offset:(NSInteger)offset completion:(void (^)(NSArray *posts, NSString *errorMessage))completion;
- (void)getBlogPost:(NSInteger)postId completion:(void (^)(MICFeedPost *post, NSString *errorMessage))completion;
- (void)getBlogComments:(NSInteger)postId completion:(void (^)(NSArray *comments, NSString *errorMessage))completion;
- (void)addBlogComment:(NSInteger)postId message:(NSString *)message completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)createBlogPostTitle:(NSString *)title message:(NSString *)message completion:(void (^)(BOOL success, NSString *errorMessage))completion;

- (void)getGroupsWithCompletion:(void (^)(NSArray *groups, NSString *errorMessage))completion;
- (void)getGroupPosts:(NSInteger)groupId completion:(void (^)(NSArray *posts, NSString *errorMessage))completion;
- (void)joinGroup:(NSInteger)groupId join:(BOOL)join completion:(void (^)(BOOL success, NSString *errorMessage))completion;
- (void)addGroupPost:(NSInteger)groupId title:(NSString *)title message:(NSString *)message completion:(void (^)(BOOL success, NSString *errorMessage))completion;

- (void)getNotificationsWithCompletion:(void (^)(NSArray *notifications, NSString *errorMessage))completion;
- (void)markNotificationReadSource:(NSString *)source refId:(NSString *)refId completion:(void (^)(BOOL success))completion;

- (void)getFriendsWithCompletion:(void (^)(NSArray *friends, NSString *errorMessage))completion;
- (void)getIncomingRequestsWithCompletion:(void (^)(NSArray *requests, NSString *errorMessage))completion;
- (void)friendAction:(NSString *)action username:(NSString *)username completion:(void (^)(BOOL success, NSString *errorMessage))completion;

@end