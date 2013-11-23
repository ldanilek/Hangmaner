//
//  HMKeyboardView.h
//  Hangmaner
//
//  Created by Lee Danilek on 7/12/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "HMSettings.h"

@protocol HMKeyboardDataSource <NSObject>

- (BOOL)letterIsBest:(NSString *)letter;
- (int)percentageForLetter:(NSString *)letter;
- (BOOL)letterWasGuessedRight:(NSString *)letter;
- (BOOL)letterWasGuessedWrong:(NSString *)letter;
- (BOOL)enableLetter:(NSString *)letter;//if not enabled, letter will not show unless guessed right or wrong. Also letter cannot be pressed if disabled

- (int)rowCount;
- (NSArray *)lettersForRow:(int)row;
- (int)maxColumnCount;

- (BOOL)hasLoaded;//don't make all letters flash into a certain state while loading and then flash back

@end

@protocol HMKeyboardDelegate <NSObject>

- (void)keyPressed:(NSString *)key;

@end

@interface HMKeyboardView : UIView

@property (nonatomic, weak) IBOutlet id <HMKeyboardDataSource> dataSource;
@property (nonatomic, weak) IBOutlet id <HMKeyboardDelegate> delegate;

@property (nonatomic) BOOL displaysStats;

- (void)reloadData;

@property (nonatomic) HMKeyboardLayout layout;

@end