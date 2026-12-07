//
//  HMNewGameViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMNewGameViewController.h"

@interface HMNewGameViewController () <UITextFieldDelegate, UIScrollViewDelegate, UIPickerViewDataSource, UIPickerViewDelegate> {
    int textChanges;
}
@property (weak, nonatomic) IBOutlet UIScrollView *scrollView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *segmentedControl;

@property (nonatomic, strong) NSOperationQueue *queue;//for custom difficulty calculation
@property (atomic) int randomizeCounter;
@property (nonatomic) CGFloat originalPageWidth;
@property (nonatomic, strong) NSArray<NSValue *> *originalSubviewFrames;
@property (nonatomic, strong) NSArray<UIView *> *trackedScrollSubviews;
@property (nonatomic) CGFloat lastLayoutWidth;

@end

@implementation HMNewGameViewController

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    [_queue cancelAllOperations];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
}

- (int)selectedComputerWordCount {
    if (!_selectedComputerWordCount) {
        _selectedComputerWordCount = 1;
    }
    return _selectedComputerWordCount;
}

- (IBAction)done:(id)sender {
    UITextField *activeField = nil;
    if (self.segmentedControl.selectedSegmentIndex == 1) {
        activeField = self.customField;
    } else {
        if ([self.initialConfigField isFirstResponder] && self.initialConfigField.text.length) {
            activeField = self.initialConfigField;
        } else if (self.letterCountField.text.length) {
            activeField = self.letterCountField;
        } else if (self.initialConfigField.text.length) {
            activeField = self.initialConfigField;
        } else if (self.customField.text.length) {
            activeField = self.customField;
        }
    }
    if (activeField) {
        [self textFieldDone:activeField];
    }
}

- (IBAction)back:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)textFieldDone:(UITextField *)textField {
    NSString *trimmed = [textField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length) {
        HMObject *hangman = nil;
        if (textField == self.letterCountField) {
            hangman = [HMObject blankHangmanWithWordLetters:trimmed];
        } else if (textField == self.initialConfigField) {
            hangman = [HMObject hangmanWithConfiguration:trimmed];
        } else if (textField == self.customField) {
            hangman = [HMObject blankHangmanWithWords:trimmed];
        }
        if (hangman && hangman.hangman.length > 0) {
            [self.delegate newGame:self startedWithHangman:hangman createdByComputer:NO];
        }
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self textFieldDone:textField];
    return textField.text.length > 0;
}

- (NSOperationQueue *)queue {
    if (!_queue) {
        _queue = [[NSOperationQueue alloc] init];
    }
    return _queue;
}

- (void)loadCustomWordDifficulty:(NSString *)phrase {
    int changeCount = textChanges;
    __weak typeof(self) weakSelf = self;
    [self.queue addOperationWithBlock:^{
        NSUInteger wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:phrase];
        NSString *difficulty = (wrong == NSUIntegerMax) ? @"∞" : [NSString stringWithFormat:@"%lu", (unsigned long)wrong];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) {
                return;
            }
            if (changeCount == strongSelf->textChanges) {
                strongSelf.customDifficultyLabel.text = difficulty;
                [strongSelf.customDifficultyIndicator stopAnimating];
            }
        }];
    }];
}

#define WAIT_BEFORE_LOAD_DIFFICULTY 1.5 //wait this long before assume that word entering is complete

- (void)updateDoneButtonState {
    if (self.segmentedControl.selectedSegmentIndex == 0) {
        self.doneButton.enabled = (self.letterCountField.text.length > 0 || self.initialConfigField.text.length > 0);
    } else if (self.segmentedControl.selectedSegmentIndex == 1) {
        self.doneButton.enabled = (self.customField.text.length > 0);
    } else {
        self.doneButton.enabled = NO;
    }
}

- (void)textChanged:(NSNotification *)notification {
    [self updateDoneButtonState];
    if (notification.object == self.customField) {
        self.customDifficultyLabel.text = nil;
        NSString *phrase = [[self.customField.text lowercaseString] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        textChanges++;
        [self.queue cancelAllOperations];
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(loadCustomWordDifficulty:) object:nil];
        [NSObject cancelPreviousPerformRequestsWithTarget:self];
        if (phrase.length > 0) {
            [self.customDifficultyIndicator startAnimating];
            [self performSelector:@selector(loadCustomWordDifficulty:) withObject:phrase afterDelay:WAIT_BEFORE_LOAD_DIFFICULTY];
        } else {
            [self.customDifficultyIndicator stopAnimating];
        }
    }
}

- (IBAction)random:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject blankHangmanWithWords:[HMObject randomWord]] createdByComputer:YES];
}

- (IBAction)chosenRandom:(id)sender {
    NSString *title = [sender currentTitle];
    if (title.length > 0) {
        [self.delegate newGame:self startedWithHangman:[HMObject blankHangmanWithWords:title] createdByComputer:NO];
    }
}

- (IBAction)randomize:(id)sender {
    NSString *randomWord = [HMObject randomWord];
    [self.randomButton setTitle:randomWord forState:UIControlStateNormal];
    self.randomDifficultyLabel.text = nil;
    [self.randomDifficultyIndicator startAnimating];
    static NSOperationQueue *queue;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        queue = [[NSOperationQueue alloc] init];
    });
    self.randomizeCounter++;
    int currentRandomizeCount = self.randomizeCounter;
    __weak typeof(self) weakSelf = self;
    [queue cancelAllOperations];
    [queue addOperationWithBlock:^{
        NSUInteger wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:randomWord];
        NSString *difficulty = (wrong == NSUIntegerMax) ? @"∞" : [NSString stringWithFormat:@"%lu", (unsigned long)wrong];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) {
                return;
            }
            if (currentRandomizeCount == strongSelf.randomizeCounter) {
                strongSelf.randomDifficultyLabel.text = difficulty;
                [strongSelf.randomDifficultyIndicator stopAnimating];
            }
        }];
    }];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    for (UIView *subview in self.view.subviews) {
        if ([subview isKindOfClass:[UILabel class]]) {
            ((UILabel *)subview).textColor = [UIColor labelColor];
        }
    }
    for (UIView *subview in self.scrollView.subviews) {
        if ([subview isKindOfClass:[UILabel class]]) {
            ((UILabel *)subview).textColor = [UIColor labelColor];
        }
    }

    // Record original storyboard frames so 3-page layout scales cleanly to any modern screen width
    self.originalPageWidth = self.scrollView.bounds.size.width > 0 ? self.scrollView.bounds.size.width : 320.0;
    NSMutableArray<UIView *> *subviews = [NSMutableArray array];
    NSMutableArray<NSValue *> *frames = [NSMutableArray array];
    for (UIView *subview in self.scrollView.subviews) {
        [subviews addObject:subview];
        [frames addObject:[NSValue valueWithCGRect:subview.frame]];
    }
    self.trackedScrollSubviews = [subviews copy];
    self.originalSubviewFrames = [frames copy];

    self.letterCountField.accessibilityIdentifier = @"letterCountField";
    self.initialConfigField.accessibilityIdentifier = @"initialConfigField";
    self.customField.accessibilityIdentifier = @"customWordField";
    self.randomButton.accessibilityIdentifier = @"randomWordButton";
    self.segmentedControl.accessibilityIdentifier = @"whoThinksSegmentedControl";
    self.pickerView.accessibilityIdentifier = @"computerWordCountPicker";

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textChanged:) name:UITextFieldTextDidChangeNotification object:nil];
    [self.letterCountField becomeFirstResponder];
    [self randomize:nil];
    self.customDifficultyLabel.text = nil;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat pageWidth = self.scrollView.bounds.size.width;
    CGFloat pageHeight = self.scrollView.bounds.size.height;
    if (pageWidth <= 0) {
        return;
    }
    if (pageWidth != self.lastLayoutWidth) {
        self.lastLayoutWidth = pageWidth;
        self.scrollView.contentSize = CGSizeMake(pageWidth * 3.0, pageHeight);
        CGFloat origWidth = self.originalPageWidth;
        CGFloat xOffset = (pageWidth - origWidth) / 2.0;
        for (NSUInteger i = 0; i < self.trackedScrollSubviews.count; i++) {
            UIView *subview = self.trackedScrollSubviews[i];
            CGRect origFrame = [self.originalSubviewFrames[i] CGRectValue];
            NSInteger pageIndex = (NSInteger)floor(origFrame.origin.x / origWidth);
            if (pageIndex < 0) pageIndex = 0;
            if (pageIndex > 2) pageIndex = 2;
            CGFloat relX = origFrame.origin.x - pageIndex * origWidth;
            subview.frame = CGRectMake(pageIndex * pageWidth + xOffset + relX, origFrame.origin.y, origFrame.size.width, origFrame.size.height);
        }
        NSInteger selected = self.segmentedControl.selectedSegmentIndex;
        if (selected >= 0 && selected < 3) {
            [self.scrollView setContentOffset:CGPointMake(selected * pageWidth, 0) animated:NO];
        }
    }
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    CGFloat width = scrollView.frame.size.width;
    if (width <= 0) {
        return;
    }
    NSInteger page = (NSInteger)llround(scrollView.contentOffset.x / width);
    if (page < 0) page = 0;
    if (page > 2) page = 2;
    self.segmentedControl.selectedSegmentIndex = page;
    [self updateDoneButtonState];
    [self setKeyboardForIndex:(int)page delay:NO];
}

- (void)dismissKeyboard {
    if ([self.initialConfigField isFirstResponder]) [self.initialConfigField resignFirstResponder];
    if ([self.letterCountField isFirstResponder]) [self.letterCountField resignFirstResponder];
    if ([self.customField isFirstResponder]) [self.customField resignFirstResponder];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat width = scrollView.frame.size.width;
    if (width <= 0) {
        return;
    }
    int currentIndex = (int)(scrollView.contentOffset.x / width);
    BOOL scrollingRight = scrollView.contentOffset.x > currentIndex * width;
    if (currentIndex == 1 && scrollingRight) {//will get rid of keyboard
        [self dismissKeyboard];
    }
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

- (void)openKeyboardForIndex:(NSNumber *)index {//delay
    if ([index intValue] == 0) {
        if (self.initialConfigField.text.length) {
            [self.initialConfigField becomeFirstResponder];
        } else {
            [self.letterCountField becomeFirstResponder];
        }
    } else if ([index intValue] == 1) {
        [self.customField becomeFirstResponder];
    }
}

#define KEYBOARD_DELAY .5

- (void)setKeyboardForIndex:(int)index delay:(BOOL)delay {
    if (index == 2) {//will get rid of keyboard
        [self dismissKeyboard];
    } else {
        if (delay) [self performSelector:@selector(openKeyboardForIndex:) withObject:@(index) afterDelay:KEYBOARD_DELAY];
        else [self openKeyboardForIndex:@(index)];
    }
}

- (IBAction)segmentedControlChanged:(UISegmentedControl *)sender {
    [self updateDoneButtonState];
    [self.scrollView scrollRectToVisible:CGRectMake(self.scrollView.frame.size.width * [sender selectedSegmentIndex], 0, self.scrollView.frame.size.width, self.scrollView.frame.size.height) animated:YES];
    [self setKeyboardForIndex:(int)[sender selectedSegmentIndex] delay:YES];
}

#define MAX_WORDS 20

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    return MAX_WORDS;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component {
    return [NSString stringWithFormat:@"%d", (int)row + 1];
}

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 1;
}

- (IBAction)newComputerGame:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject randomWithWordCount:self.selectedComputerWordCount] createdByComputer:YES];
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    self.selectedComputerWordCount = (int)row + 1;
}

@end
