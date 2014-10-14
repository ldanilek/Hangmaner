//
//  HMNewGameViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMNewGameViewController.h"
#import <iAd/iAd.h>

@interface HMNewGameViewController () <UITextFieldDelegate, UIScrollViewDelegate, UIPickerViewDataSource, UIPickerViewDelegate, ADBannerViewDelegate> {
    int textChanges;
}
@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *segmentedControl;

@property (nonatomic, strong) NSOperationQueue *queue;//for custom difficulty calculation
@property (atomic) int randomizeCounter;

@end

@implementation HMNewGameViewController

- (void)bannerView:(ADBannerView *)banner didFailToReceiveAdWithError:(NSError *)error {
    NSLog(@"Error loading ad: %@", error);
    [banner removeFromSuperview];
}

- (int)selectedComputerWordCount {
    if (!_selectedComputerWordCount) {
        _selectedComputerWordCount=1;
    }
    return _selectedComputerWordCount;
}

- (IBAction)done:(id)sender {
    [self textFieldDone:self.letterCountField.text.length?self.letterCountField:(self.initialConfigField.text.length?self.initialConfigField:self.customField)];
}

- (IBAction)back:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)textFieldDone:(UITextField *)textField {
    if (textField.text.length) {
        HMObject *hangman;
        if (textField==self.letterCountField) {
            hangman = [HMObject blankHangmanWithWordLetters:textField.text];
        } else if (textField==self.initialConfigField) {
            hangman = [HMObject hangmanWithConfiguration:textField.text];
        } else if (textField==self.customField) {
            hangman = [HMObject blankHangmanWithWords:textField.text];
        }
        [self.delegate newGame:self startedWithHangman:hangman createdByComputer:NO];
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self textFieldDone:textField];
    return textField.text.length;
}

- (NSOperationQueue *)queue {
    if (!_queue) {
        _queue=[[NSOperationQueue alloc] init];
    }
    return _queue;
}

- (void)loadCustomWordDifficulty:(NSString *)phrase {
    int changeCount = textChanges;
    [self.queue addOperationWithBlock:^{
        NSString *difficulty = [NSString stringWithFormat:@"%d", (int)[HMObject wrongGuessesWhenLogicallySolvingForPhrase:phrase]];
        if ([difficulty hasPrefix:@"-"]) {
            difficulty = @"∞";
        }
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            if (changeCount==textChanges) {
                self.customDifficultyLabel.text=difficulty;
                [self.customDifficultyIndicator stopAnimating];
            }
        }];
    }];
}

#define WAIT_BEFORE_LOAD_DIFFICULTY 1.5 //wait this long before assume that word entering is complete

- (void)textChanged:(NSNotification *)notification {
    self.doneButton.enabled = [notification.object text].length!=0;
    if (notification.object==self.customField) {
        self.customDifficultyLabel.text=nil;
        [self.customDifficultyIndicator startAnimating];
        NSString *phrase = [self.customField.text lowercaseString];
        textChanges++;
        [self.queue cancelAllOperations];
        
        [NSObject cancelPreviousPerformRequestsWithTarget:self];
        [self performSelector:@selector(loadCustomWordDifficulty:) withObject:phrase afterDelay:WAIT_BEFORE_LOAD_DIFFICULTY];
    }
}

- (IBAction)random:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject blankHangmanWithWords:[HMObject randomWord]] createdByComputer:YES];
}

- (IBAction)chosenRandom:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject blankHangmanWithWords:[sender currentTitle]] createdByComputer:NO];
}

- (IBAction)randomize:(id)sender {
    NSString *randomWord = [HMObject randomWord];
    [self.randomButton setTitle:randomWord forState:UIControlStateNormal];
    self.randomDifficultyLabel.text=nil;
    [self.randomDifficultyIndicator startAnimating];
    static NSOperationQueue *queue;
    if (!queue) {
        queue=[[NSOperationQueue alloc] init];
    }
    self.randomizeCounter++;
    int currentRandomizeCount = self.randomizeCounter;
    [queue cancelAllOperations];
    [queue addOperationWithBlock:^{
        NSString *difficulty = [NSString stringWithFormat:@"%d", (int)[HMObject wrongGuessesWhenLogicallySolvingForPhrase:randomWord]];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            if (currentRandomizeCount==self.randomizeCounter) {
                self.randomDifficultyLabel.text=difficulty;
                [self.randomDifficultyIndicator stopAnimating];
            }
        }];
    }];
}

- (void)viewDidLoad
{
    self.canDisplayBannerAds=YES;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textChanged:) name:UITextFieldTextDidChangeNotification object:nil];
    [self.letterCountField becomeFirstResponder];
    [self randomize:nil];
    self.customDifficultyLabel.text=nil;
    self.scrollView.contentSize=CGSizeMake(self.scrollView.frame.size.width*3, self.scrollView.frame.size.height);
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    self.segmentedControl.selectedSegmentIndex=scrollView.contentOffset.x/scrollView.frame.size.width;
    [self setKeyboardForIndex:(int)self.segmentedControl.selectedSegmentIndex delay:NO];
}

- (void)dismissKeyboard {
    if ([self.initialConfigField isFirstResponder]) [self.initialConfigField resignFirstResponder];
    if ([self.letterCountField isFirstResponder])[self.letterCountField resignFirstResponder];
    if ([self.customField isFirstResponder]) [self.customField resignFirstResponder];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    int currentIndex = scrollView.contentOffset.x/scrollView.frame.size.width;
    BOOL scrollingRight = scrollView.contentOffset.x > currentIndex*scrollView.frame.size.width;
    if (currentIndex==1 && scrollingRight) {//will get rid of keyboard
        [self dismissKeyboard];
    }
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)openKeyboardForIndex:(NSNumber *)index {//delay
    if ([index intValue]==0) {
        if (self.initialConfigField.text.length) {
            [self.initialConfigField becomeFirstResponder];
        } else {
            [self.letterCountField becomeFirstResponder];
        }
    } else if ([index intValue]==1) {
        [self.customField becomeFirstResponder];
    }
}

#define KEYBOARD_DELAY .5

- (void)setKeyboardForIndex:(int)index delay:(BOOL)delay {
    if (index==2) {//will get rid of keyboard
        [self dismissKeyboard];
    } else {
        if (delay) [self performSelector:@selector(openKeyboardForIndex:) withObject:@(index) afterDelay:KEYBOARD_DELAY];
        else [self openKeyboardForIndex:@(index)];
    }
}

- (IBAction)segmentedControlChanged:(UISegmentedControl *)sender {
    [self.scrollView scrollRectToVisible:CGRectMake(self.scrollView.frame.size.width*[sender selectedSegmentIndex], 0, self.scrollView.frame.size.width, self.scrollView.frame.size.height) animated:YES];
    [self setKeyboardForIndex:(int)[sender selectedSegmentIndex] delay:YES];
}

#define MAX_WORDS 20

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    return MAX_WORDS;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component {
    return [NSString stringWithFormat:@"%d", (int)row+1];
}

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 1;
}

- (IBAction)newComputerGame:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject randomWithWordCount:self.selectedComputerWordCount] createdByComputer:YES];
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    self.selectedComputerWordCount=(int)row+1;
}

@end
