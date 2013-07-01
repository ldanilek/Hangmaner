//
//  HMNewGameViewController.h
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@class HMNewGameViewController;
#import "HMObject.h"

@protocol NewGameDelegate <NSObject>

- (void)newGame:(HMNewGameViewController *)game startedWithHangman:(HMObject *)hangman;

@end

@interface HMNewGameViewController : UIViewController

@property (nonatomic, weak) IBOutlet UITextField *letterCountField;
@property (nonatomic, weak) IBOutlet UITextField *initialConfigField;

@property (nonatomic, weak) IBOutlet UIBarButtonItem *doneButton;
-(IBAction)done:(id)sender;

- (IBAction)back:(id)sender;

@property (weak) id <NewGameDelegate> delegate;

@property (weak, nonatomic) IBOutlet UIButton *randomButton;
- (IBAction)chosenRandom:(id)sender;
- (IBAction)random:(id)sender;

@end
