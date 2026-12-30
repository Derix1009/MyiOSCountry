#import "MICIcons.h"

@implementation MICIcons

+ (UIImage *)tintImage:(UIImage *)image withColor:(UIColor *)color {
    if (!image || !color) return image;
    UIGraphicsBeginImageContextWithOptions(image.size, NO, image.scale);
    CGRect r = CGRectMake(0, 0, image.size.width, image.size.height);
    [color setFill];
    UIRectFill(r);
    [image drawInRect:r blendMode:kCGBlendModeDestinationIn alpha:1.0];
    UIImage *out = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return out;
}

+ (UIImage *)feedIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    [[UIColor blackColor] setFill];
    UIBezierPath *page = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(3, 3, 18, 18) cornerRadius:2.5];
    page.lineWidth = 1.8; [page stroke];
    [[UIBezierPath bezierPathWithRect:CGRectMake(6.5, 7, 11, 2)] fill];
    [[UIBezierPath bezierPathWithRect:CGRectMake(6.5, 11, 11, 1.8)] fill];
    [[UIBezierPath bezierPathWithRect:CGRectMake(6.5, 15, 7, 1.8)] fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)forumIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    [[UIColor blackColor] setFill];
    UIBezierPath *bubble = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(2, 3, 20, 14) cornerRadius:3.5];
    bubble.lineWidth = 1.8; [bubble stroke];
    UIBezierPath *tail = [UIBezierPath bezierPath];
    [tail moveToPoint:CGPointMake(7, 17)]; [tail addLineToPoint:CGPointMake(6, 21)]; [tail addLineToPoint:CGPointMake(12, 17)];
    tail.lineWidth = 1.8; [tail stroke];
    [[UIBezierPath bezierPathWithRect:CGRectMake(6, 7.5, 12, 1.8)] fill];
    [[UIBezierPath bezierPathWithRect:CGRectMake(6, 11.5, 8, 1.8)] fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)messagesIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *rect = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(2, 5, 20, 14) cornerRadius:2.5];
    rect.lineWidth = 1.8; [rect stroke];
    UIBezierPath *flap = [UIBezierPath bezierPath];
    [flap moveToPoint:CGPointMake(2.5, 6)]; [flap addLineToPoint:CGPointMake(12, 13.5)]; [flap addLineToPoint:CGPointMake(21.5, 6)];
    flap.lineWidth = 1.8; [flap stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)friendsIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *h1 = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(5, 4, 6.5, 6.5)];
    h1.lineWidth = 1.7; [h1 stroke];
    UIBezierPath *b1 = [UIBezierPath bezierPath];
    [b1 moveToPoint:CGPointMake(2.5, 19.5)]; [b1 addCurveToPoint:CGPointMake(14, 19.5) controlPoint1:CGPointMake(3.5, 13.5) controlPoint2:CGPointMake(13, 13.5)];
    b1.lineWidth = 1.7; [b1 stroke];
    UIBezierPath *h2 = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(13.5, 5.5, 5.5, 5.5)];
    h2.lineWidth = 1.6; [h2 stroke];
    UIBezierPath *b2 = [UIBezierPath bezierPath];
    [b2 moveToPoint:CGPointMake(14.5, 14.5)]; [b2 addCurveToPoint:CGPointMake(21.5, 19.5) controlPoint1:CGPointMake(18, 14) controlPoint2:CGPointMake(21, 16)];
    b2.lineWidth = 1.6; [b2 stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)profileIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *head = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(8, 3, 8, 8)];
    head.lineWidth = 1.8; [head stroke];
    UIBezierPath *body = [UIBezierPath bezierPath];
    [body moveToPoint:CGPointMake(4, 21)]; [body addCurveToPoint:CGPointMake(20, 21) controlPoint1:CGPointMake(5, 13.5) controlPoint2:CGPointMake(19, 13.5)];
    body.lineWidth = 1.8; [body stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)backIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *p = [UIBezierPath bezierPath];
    [p moveToPoint:CGPointMake(19, 12)]; [p addLineToPoint:CGPointMake(5, 12)];
    [p moveToPoint:CGPointMake(11, 6)]; [p addLineToPoint:CGPointMake(5, 12)]; [p addLineToPoint:CGPointMake(11, 18)];
    p.lineWidth = 2.0; p.lineCapStyle = kCGLineCapRound; p.lineJoinStyle = kCGLineJoinRound;
    [p stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)refreshIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *arc = [UIBezierPath bezierPathWithArcCenter:CGPointMake(12, 12) radius:7.0 startAngle:-M_PI_4 endAngle:M_PI * 1.45 clockwise:YES];
    arc.lineWidth = 2.0; arc.lineCapStyle = kCGLineCapRound;
    [arc stroke];
    UIBezierPath *arr = [UIBezierPath bezierPath];
    [arr moveToPoint:CGPointMake(14.5, 4.5)]; [arr addLineToPoint:CGPointMake(18.5, 7.2)]; [arr addLineToPoint:CGPointMake(14.2, 9.5)];
    arr.lineWidth = 2.0; arr.lineCapStyle = kCGLineCapRound; arr.lineJoinStyle = kCGLineJoinRound;
    [arr stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)addIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *p = [UIBezierPath bezierPath];
    [p moveToPoint:CGPointMake(12, 5)]; [p addLineToPoint:CGPointMake(12, 19)];
    [p moveToPoint:CGPointMake(5, 12)]; [p addLineToPoint:CGPointMake(19, 12)];
    p.lineWidth = 2.2; p.lineCapStyle = kCGLineCapRound;
    [p stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)searchIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *c = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(4, 4, 12, 12)];
    c.lineWidth = 2.0; [c stroke];
    UIBezierPath *h = [UIBezierPath bezierPath];
    [h moveToPoint:CGPointMake(14.5, 14.5)]; [h addLineToPoint:CGPointMake(20, 20)];
    h.lineWidth = 2.2; h.lineCapStyle = kCGLineCapRound;
    [h stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)shareIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *p = [UIBezierPath bezierPath];
    [p moveToPoint:CGPointMake(12, 14)]; [p addLineToPoint:CGPointMake(12, 4)];
    [p moveToPoint:CGPointMake(8, 8)]; [p addLineToPoint:CGPointMake(12, 4)]; [p addLineToPoint:CGPointMake(16, 8)];
    [p moveToPoint:CGPointMake(6, 12)]; [p addLineToPoint:CGPointMake(6, 19)]; [p addLineToPoint:CGPointMake(18, 19)]; [p addLineToPoint:CGPointMake(18, 12)];
    p.lineWidth = 1.9; p.lineCapStyle = kCGLineCapRound; p.lineJoinStyle = kCGLineJoinRound;
    [p stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)editIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor blackColor] setStroke];
    UIBezierPath *p = [UIBezierPath bezierPath];
    [p moveToPoint:CGPointMake(4, 20)]; [p addLineToPoint:CGPointMake(5.5, 14.5)]; [p addLineToPoint:CGPointMake(16.5, 3.5)];
    [p addLineToPoint:CGPointMake(20.5, 7.5)]; [p addLineToPoint:CGPointMake(9.5, 18.5)]; [p closePath];
    p.lineWidth = 1.8; p.lineJoinStyle = kCGLineJoinRound;
    [p stroke];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)githubIconWithColor:(UIColor *)color {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [(color ?: [UIColor blackColor]) setFill];
    UIBezierPath *p = [UIBezierPath bezierPath];
    [p moveToPoint:CGPointMake(12, 2)];
    [p addCurveToPoint:CGPointMake(2, 12.2) controlPoint1:CGPointMake(6.48, 2) controlPoint2:CGPointMake(2, 6.58)];
    [p addCurveToPoint:CGPointMake(8.84, 21.9) controlPoint1:CGPointMake(2, 16.7) controlPoint2:CGPointMake(4.86, 20.5)];
    [p addCurveToPoint:CGPointMake(9.5, 21.2) controlPoint1:CGPointMake(9.34, 22) controlPoint2:CGPointMake(9.5, 21.7)];
    [p addLineToPoint:CGPointMake(9.5, 19.3)];
    [p addCurveToPoint:CGPointMake(6.1, 17.8) controlPoint1:CGPointMake(7, 19.8) controlPoint2:CGPointMake(6.5, 18.2)];
    [p addCurveToPoint:CGPointMake(5.2, 16.7) controlPoint1:CGPointMake(5.8, 17.1) controlPoint2:CGPointMake(5.3, 16.8)];
    [p addCurveToPoint:CGPointMake(6.4, 17.1) controlPoint1:CGPointMake(5.8, 16.6) controlPoint2:CGPointMake(6.2, 16.9)];
    [p addCurveToPoint:CGPointMake(9.6, 18.2) controlPoint1:CGPointMake(7.2, 18.4) controlPoint2:CGPointMake(8.5, 18.5)];
    [p addCurveToPoint:CGPointMake(10.3, 16.9) controlPoint1:CGPointMake(9.7, 17.6) controlPoint2:CGPointMake(10, 17.2)];
    [p addCurveToPoint:CGPointMake(6.2, 12.4) controlPoint1:CGPointMake(7.8, 16.6) controlPoint2:CGPointMake(6.2, 15.6)];
    [p addCurveToPoint:CGPointMake(7.2, 9.6) controlPoint1:CGPointMake(6.2, 11.3) controlPoint2:CGPointMake(6.6, 10.4)];
    [p addCurveToPoint:CGPointMake(7.3, 6.8) controlPoint1:CGPointMake(7.1, 9.3) controlPoint2:CGPointMake(6.8, 8.2)];
    [p addCurveToPoint:CGPointMake(10, 7.9) controlPoint1:CGPointMake(8.1, 6.5) controlPoint2:CGPointMake(9.9, 7.8)];
    [p addCurveToPoint:CGPointMake(14, 7.9) controlPoint1:CGPointMake(11.3, 7.6) controlPoint2:CGPointMake(12.7, 7.6)];
    [p addCurveToPoint:CGPointMake(16.7, 6.8) controlPoint1:CGPointMake(14.1, 7.8) controlPoint2:CGPointMake(15.9, 6.5)];
    [p addCurveToPoint:CGPointMake(16.8, 9.6) controlPoint1:CGPointMake(17.2, 8.2) controlPoint2:CGPointMake(16.9, 9.3)];
    [p addCurveToPoint:CGPointMake(17.8, 12.4) controlPoint1:CGPointMake(17.4, 10.4) controlPoint2:CGPointMake(17.8, 11.3)];
    [p addCurveToPoint:CGPointMake(13.7, 16.9) controlPoint1:CGPointMake(17.8, 15.6) controlPoint2:CGPointMake(16.2, 16.6)];
    [p addCurveToPoint:CGPointMake(14.5, 18.8) controlPoint1:CGPointMake(14.2, 17.3) controlPoint2:CGPointMake(14.5, 18)];
    [p addLineToPoint:CGPointMake(14.5, 21.2)];
    [p addCurveToPoint:CGPointMake(15.16, 21.9) controlPoint1:CGPointMake(14.5, 21.7) controlPoint2:CGPointMake(14.66, 22)];
    [p addCurveToPoint:CGPointMake(22, 12.2) controlPoint1:CGPointMake(19.14, 20.5) controlPoint2:CGPointMake(22, 16.7)];
    [p addCurveToPoint:CGPointMake(12, 2) controlPoint1:CGPointMake(22, 6.58) controlPoint2:CGPointMake(17.52, 2)];
    [p closePath];
    [p fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (UIImage *)telegramIcon {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(24, 24), NO, 0.0);
    [[UIColor colorWithRed:0.16 green:0.65 blue:0.89 alpha:1.0] setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, 22, 22)] fill];
    [[UIColor whiteColor] setFill];
    UIBezierPath *plane = [UIBezierPath bezierPath];
    [plane moveToPoint:CGPointMake(5.5, 12.2)]; [plane addLineToPoint:CGPointMake(17.2, 7.6)];
    [plane addLineToPoint:CGPointMake(15.1, 17.2)]; [plane addLineToPoint:CGPointMake(11.3, 14.4)];
    [plane addLineToPoint:CGPointMake(9.4, 16.2)]; [plane addLineToPoint:CGPointMake(9.7, 13.3)];
    [plane addLineToPoint:CGPointMake(15.4, 9.0)]; [plane addLineToPoint:CGPointMake(8.4, 12.8)];
    [plane closePath]; [plane fill];
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

@end