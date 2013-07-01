//
//  HMNewGameViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMNewGameViewController.h"

@interface HMNewGameViewController () <UITextFieldDelegate>

@end

@implementation HMNewGameViewController

- (IBAction)done:(id)sender {
    [self textFieldDone:self.letterCountField.text.length?self.letterCountField:self.initialConfigField];
}

- (IBAction)back:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)textFieldDone:(UITextField *)textField {
    if (textField.text.length) {
        HMObject *hangman;
        if (textField==self.letterCountField) {
            hangman = [HMObject blankHangmanWithLetters:[textField.text integerValue]];
        } else if (textField==self.initialConfigField) {
            hangman = [HMObject hangmanWithConfiguration:textField.text];
        }
        [self.delegate newGame:self startedWithHangman:hangman];
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self textFieldDone:textField];
    return textField.text.length;
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)textChanged:(NSNotification *)notification {
    self.doneButton.enabled = [notification.object text].length!=0;
}

- (IBAction)random:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject blankHangmanWithLetters:[HMObject randomWord].length]];
}

- (IBAction)chosenRandom:(id)sender {
    [self.delegate newGame:self startedWithHangman:[HMObject blankHangmanWithLetters:[sender currentTitle].length]];
}

- (void)viewDidLoad
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textChanged:) name:UITextFieldTextDidChangeNotification object:self.letterCountField];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textChanged:) name:UITextFieldTextDidChangeNotification object:self.initialConfigField];
    [self.letterCountField becomeFirstResponder];
    [self.randomButton setTitle:[HMObject randomWord] forState:UIControlStateNormal];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
