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

- (void)newGame:(HMNewGameViewController *)game startedWithHangman:(HMObject *)hangman createdByComputer:(BOOL)computer;

@end

@interface HMNewGameViewController : UIViewController

@property (nonatomic, weak) IBOutlet UITextField *letterCountField;
@property (nonatomic, weak) IBOutlet UITextField *initialConfigField;
@property (nonatomic, weak) IBOutlet UITextField *customField;

@property (nonatomic, weak) IBOutlet UIBarButtonItem *doneButton;
-(IBAction)done:(id)sender;

- (IBAction)back:(id)sender;

@property (weak) id <NewGameDelegate> delegate;
@property (weak, nonatomic) IBOutlet UIPickerView *pickerView;

@property (weak, nonatomic) IBOutlet UIButton *randomButton;
- (IBAction)chosenRandom:(id)sender;
- (IBAction)randomize:(id)sender;

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *randomDifficultyIndicator;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *customDifficultyIndicator;
@property (weak, nonatomic) IBOutlet UILabel *randomDifficultyLabel;
@property (weak, nonatomic) IBOutlet UILabel *customDifficultyLabel;
- (IBAction)segmentedControlChanged:(id)sender;

@property (nonatomic) int selectedComputerWordCount;

- (IBAction)newComputerGame:(id)sender;

@end
