#import <Foundation/Foundation.h>

@interface MICBoard : NSObject
@property (copy, nonatomic) NSString *boardId;
@property (copy, nonatomic) NSString *categoryName;
@property (assign, nonatomic) NSInteger categoryOrder;
@property (copy, nonatomic) NSString *name;
@property (copy, nonatomic) NSString *boardDescription;
@property (assign, nonatomic) NSInteger threads;
@property (assign, nonatomic) NSInteger posts;
@property (strong, nonatomic) NSDate *lastPostTime;
@property (copy, nonatomic) NSString *lastPoster;
@end

@interface MICThread : NSObject
@property (copy, nonatomic) NSString *threadId;
@property (copy, nonatomic) NSString *subject;
@property (copy, nonatomic) NSString *starterName;
@property (assign, nonatomic) NSInteger replies;
@property (assign, nonatomic) NSInteger views;
@property (strong, nonatomic) NSDate *lastPostTime;
@property (copy, nonatomic) NSString *icon;
@property (assign, nonatomic) BOOL isLocked;
@property (copy, nonatomic) NSString *lastPoster;
@property (copy, nonatomic) NSString *url;
@end

@interface MICMessage : NSObject
@property (copy, nonatomic) NSString *msgId;
@property (assign, nonatomic) NSInteger position;
@property (copy, nonatomic) NSString *subject;
@property (copy, nonatomic) NSString *poster;
@property (copy, nonatomic) NSString *posterUsername;
@property (assign, nonatomic) NSInteger posterRep;
@property (copy, nonatomic) NSString *posterGroup;
@property (strong, nonatomic) NSDate *postTime;
@property (copy, nonatomic) NSString *icon;
@property (copy, nonatomic) NSString *body;
@property (copy, nonatomic) NSString *url;
@end

@interface MICMessagePage : NSObject
@property (strong, nonatomic) NSArray *messages;
@property (assign, nonatomic) NSInteger total;
@end

@interface MICProfile : NSObject
@property (copy, nonatomic) NSString *username;
@property (copy, nonatomic) NSString *name;
@property (copy, nonatomic) NSString *email;
@property (assign, nonatomic) NSInteger posts;
@property (assign, nonatomic) NSInteger rep;
@property (copy, nonatomic) NSString *status;
@property (strong, nonatomic) NSDate *registered;
@property (copy, nonatomic) NSString *location;
@property (copy, nonatomic) NSString *websiteTitle;
@property (copy, nonatomic) NSString *websiteUrl;
@property (copy, nonatomic) NSString *gender;
@property (copy, nonatomic) NSString *personalText;
@property (copy, nonatomic) NSString *signature;
@property (assign, nonatomic) BOOL hideEmail;
@end

@interface MICImDialog : NSObject
@property (copy, nonatomic) NSString *withUser;
@property (copy, nonatomic) NSString *lastSubject;
@property (copy, nonatomic) NSString *lastBodyPreview;
@property (strong, nonatomic) NSDate *lastTime;
@property (assign, nonatomic) NSInteger unreadCount;
@end

@interface MICDM : NSObject
@property (copy, nonatomic) NSString *dmId;
@property (copy, nonatomic) NSString *fromUser;
@property (copy, nonatomic) NSString *toUser;
@property (copy, nonatomic) NSString *subject;
@property (copy, nonatomic) NSString *body;
@property (strong, nonatomic) NSDate *time;
@property (assign, nonatomic) BOOL isRead;
@property (assign, nonatomic) BOOL isMine;
@end

@interface MICFeedPost : NSObject
@property (assign, nonatomic) NSInteger postId;
@property (copy, nonatomic) NSString *source;
@property (copy, nonatomic) NSString *user;
@property (copy, nonatomic) NSString *title;
@property (copy, nonatomic) NSString *message;
@property (strong, nonatomic) NSDate *createdAt;
@property (assign, nonatomic) NSInteger views;
@property (assign, nonatomic) NSInteger commentCount;
@property (copy, nonatomic) NSString *groupName;
@property (assign, nonatomic) NSInteger groupId;
@property (copy, nonatomic) NSString *url;
@end

@interface MICBlogComment : NSObject
@property (assign, nonatomic) NSInteger commentId;
@property (copy, nonatomic) NSString *user;
@property (copy, nonatomic) NSString *message;
@property (strong, nonatomic) NSDate *createdAt;
@end

@interface MICGroup : NSObject
@property (assign, nonatomic) NSInteger groupId;
@property (copy, nonatomic) NSString *name;
@property (copy, nonatomic) NSString *groupDescription;
@property (copy, nonatomic) NSString *owner;
@property (assign, nonatomic) BOOL isPublic;
@property (assign, nonatomic) NSInteger members;
@property (copy, nonatomic) NSString *myRole;
@end

@interface MICNotification : NSObject
@property (copy, nonatomic) NSString *uniqueId;
@property (copy, nonatomic) NSString *source;
@property (copy, nonatomic) NSString *refId;
@property (copy, nonatomic) NSString *title;
@property (copy, nonatomic) NSString *fromUser;
@property (strong, nonatomic) NSDate *eventTime;
@property (assign, nonatomic) BOOL isRead;
@property (copy, nonatomic) NSString *url;
@end

@interface MICFriend : NSObject
@property (copy, nonatomic) NSString *username;
@property (copy, nonatomic) NSString *realName;
@property (assign, nonatomic) BOOL isOnline;
@end