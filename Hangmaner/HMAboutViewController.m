//
//  HMAboutViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMAboutViewController.h"

@interface HMAboutViewController ()

@end

@implementation HMAboutViewController

- (IBAction)back:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{
        
    }];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSString *)text {
    if (self.type==AboutGeneral) {
        return @"\tHangmaner is the best app to use when you want to win a game of hangman.\n\n\tStart a new game and select who thinks of the hangman word (Opponent, Me, or Computer).\n\n\tWhen the opponent thinks of a word, you type the number of letters in that word. If there are multiple words, type spaces between the numbers. If you have already started a game, enter the initial configuration, like \"h-ngm-n\". Hangmaner will calculate all possible words. The total number of possible words/phrases is displayed at the top of the screen. Hangmaner then represents the probability for each letter to be in the word by changing the opacity of each letter in the keyboard. Tap on the letter you want to guess (blue bold letters are statistically best). Then tap on the placeholders (-) which represent that letter. Continue guessing until you have finished the puzzle.\n\n\tWhen you think of the hangman word, type in a custom word or tap the random word. To calculate a new random word, tap Random. The difficulty of each word is displayed on the right, indicating the number of letters that would be guessed wrong if the computer were to guess. After tapping Done, your opponent should guess letters by tapping on the keyboard. To disable analysis of possibilities, go to Settings and turn off \"Display Statistics.\" Also in Settings you can change the keyboard layout.\n\n\tWhen the computer thinks of the hangman word, choose how many words it should create and tap Play. Tap on letters to guess them. The total number of letters guessed will be displayed at the top of the screen. After a short period of calculation, the par will also be displayed there. The par is the number of letters the computer would guess before it completed the puzzle. If you complete the puzzle under par, congratulations!";
    }
    return nil;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.textView.backgroundColor = [UIColor systemBackgroundColor];
    self.textView.textColor = [UIColor labelColor];
    self.textView.text = [self text];
    self.textView.editable = NO;
    self.textView.selectable = YES;
    self.textView.textAlignment = NSTextAlignmentJustified;
    self.textView.accessibilityIdentifier = @"aboutTextView";
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
