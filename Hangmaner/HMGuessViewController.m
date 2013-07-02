//
//  HMGuessViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMGuessViewController.h"

#import "HMObject.h"

@interface HMGuessViewController () <UITextFieldDelegate>

@property (strong, nonatomic) NSMutableSet *guessed;

@end

@implementation HMGuessViewController

- (NSMutableSet *)guessed {
    if (!_guessed) {
        _guessed = [NSMutableSet setWithCapacity:26];
    }
    return _guessed;
}

- (IBAction)enterAndRepeat:(id)sender {
    if (self.letter) {
        [self.guessed addObject:self.letter];
        self.letter=nil;
    }
    
}

- (IBAction)tap:(UITapGestureRecognizer *)sender {
    if (self.letter) {
        CGPoint point = [sender locationInView:sender.view];
        CGFloat x = point.x;
        CGFloat widthOfALetter = [@"-" sizeWithFont:[(UILabel *)sender.view font]].width;
        double letters = [[(UILabel *)sender.view text] length];
        double middleOfLetters = letters/2;
        CGFloat middle = sender.view.bounds.size.width/2;
        CGFloat toMiddle = x-middle;
        int letterIndexTapped = toMiddle/widthOfALetter + middleOfLetters;
        if (letterIndexTapped<0 || letterIndexTapped>=letters) {
            return;
        }
        if ([[self.hangmanText substringWithRange:NSMakeRange(letterIndexTapped, 1)] isEqualToString:self.letter]) {
            self.hangmanText = [[self.hangmanText substringToIndex:letterIndexTapped] stringByAppendingString:[DEFAULT_PLACEHOLDER stringByAppendingString:[self.hangmanText substringFromIndex:letterIndexTapped+1]]];
        } else if ([PLACEHOLDERS containsObject:[self.hangmanText substringWithRange:NSMakeRange(letterIndexTapped, 1)]]) {
            self.hangmanText = [[self.hangmanText substringToIndex:letterIndexTapped] stringByAppendingString:[self.letter stringByAppendingString:[self.hangmanText substringFromIndex:letterIndexTapped+1]]];
        }
    }
}

- (void)setLetter:(NSString *)letter {
    if (_letter && ![self.guessed containsObject:_letter]) {
        self.hangmanText = [self.hangmanText stringByReplacingOccurrencesOfString:_letter withString:DEFAULT_PLACEHOLDER];
    }
    _letter=letter;
    self.doneButton.enabled = letter!=nil;
    if (letter) self.guessLabel.text=[NSString stringWithFormat:@"Where are the %@'s?", letter];
    else self.guessLabel.text=nil;
}

- (IBAction)done:(id)sender {
    [self.guessed addObject:self.letter];
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{
        [self.delegate guesser:self completedWithGuesses:[self.guessed copy] newHangman:self.hangmanText];
    }];
}

- (void)setHangmanText:(NSString *)hangmanText {
    _hangmanText=hangmanText;
    self.hangmanLabel.text=hangmanText;
}

- (IBAction)cancel:(id)sender {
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

- (void)guessEntered:(NSNotification *)notification {
    NSString *guess = [notification.object text];
    self.letter=guess;
    [notification.object setText:nil];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.hangmanLabel.frame.size.width>self.view.frame.size.width) {
        //[(UIScrollView *)self.hangmanLabel.superview setContentOffset:CGPointMake((self.hangmanLabel.bounds.size.width-self.hangmanLabel.superview.bounds.size.width),0) animated:YES];
        //[(UIScrollView *)self.hangmanLabel.superview setContentOffset:CGPointMake((self.hangmanLabel.bounds.size.width-self.hangmanLabel.superview.bounds.size.width)/2,0) animated:YES];
        [(UIScrollView *)self.hangmanLabel.superview flashScrollIndicators];
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    CGFloat textWidth = [self.hangmanText sizeWithFont:self.hangmanLabel.font].width;
    self.hangmanLabel.frame = CGRectMake(self.hangmanLabel.frame.origin.x, self.hangmanLabel.frame.origin.y, textWidth+10, self.hangmanLabel.frame.size.height);
    [(UIScrollView *)self.hangmanLabel.superview setContentSize:self.hangmanLabel.bounds.size];
    if (self.hangmanLabel.frame.size.width<=self.view.frame.size.width) {
        [(UIScrollView *)self.hangmanLabel.superview setContentOffset:CGPointMake((self.hangmanLabel.bounds.size.width-self.hangmanLabel.superview.bounds.size.width)/2,0) animated:NO];
    }
    [self.guessField becomeFirstResponder];
    self.hangmanLabel.text = self.hangmanText;
    self.doneButton.enabled = self.letter!=nil;
    self.letter=self.letter;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(guessEntered:) name:UITextFieldTextDidChangeNotification object:self.guessField];
	// Do any additional setup after loading the view.
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (self.letter) {
        [self done:textField];
    }
    
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    if (self.letter) {
        [self done:textField];
        return YES;
    }
    return NO;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
