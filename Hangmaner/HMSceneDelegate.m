//
//  HMSceneDelegate.m
//  Hangmaner
//

#import "HMSceneDelegate.h"

@implementation HMSceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:[UIWindowScene class]]) {
        return;
    }
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:windowScene];
    NSString *storyboardName = ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad)
        ? @"MainStoryboard_iPad"
        : @"MainStoryboard_iPhone";
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:storyboardName bundle:nil];
    window.rootViewController = [storyboard instantiateInitialViewController];
    self.window = window;
    [window makeKeyAndVisible];
}

@end
