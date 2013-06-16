//
//  HMGuessViewController.h
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@class HMGuessViewController;

@protocol GuessDelegateProtocol <NSObject>

- (void)guesser:(HMGuessViewController *)guess completedWithGuesses:(NSSet *)guesses newHangman:(NSString *)hangmanText;

@end

@interface HMGuessViewController : UIViewController

- (IBAction)done:(id)sender;
- (IBAction)cancel:(id)sender;
- (IBAction)tap:(UITapGestureRecognizer *)sender;
@property (weak, nonatomic) IBOutlet UITextField *guessField;
@property (nonatomic, weak) IBOutlet UILabel *hangmanLabel;
@property (nonatomic, strong) NSString *hangmanText;
@property (nonatomic, weak) id <GuessDelegateProtocol> delegate;
@property (nonatomic, weak) IBOutlet UIBarButtonItem *doneButton;
@property (nonatomic, weak) IBOutlet UILabel *guessLabel;
@property (nonatomic, strong) NSString *letter;

- (IBAction)enterAndRepeat:(id)sender;

@end
