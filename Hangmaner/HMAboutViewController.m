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
        return @"Hangmaner is the best app to use when you want to cheat at hangman.\nSimply enter the current state of your hangman game and Hangmaner will tell you all possible solutions. It then statistically calculates your best possible guesses.\nTell Hangmaner which letters you are guessing as you play your hangman game. Then tap on the placeholders (-) where the letter should be, and tap Done. Hangmaner will update its calculations and advice accordingly.";
    }
    return nil;
}

- (void)viewDidLoad
{
    self.textView.text = [self text];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
