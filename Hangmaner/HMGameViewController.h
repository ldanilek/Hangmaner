//
//  HMGameViewController.h
//  Hangmaner
//
//  Created by Lee Danilek on 7/2/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "HMNewGameViewController.h"
#import "HMKeyboardView.h"
#import "HMDrawerView.h"

@interface HMGameViewController : UIViewController <NewGameDelegate, HMKeyboardDataSource, HMKeyboardDelegate, UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate>

@property (nonatomic, weak) IBOutlet UIScrollView *wordsScrollView;
@property (nonatomic, weak) IBOutlet HMKeyboardView *keyboardView;

@property (nonatomic, weak) IBOutlet UILabel *hangmanLabel;
@property (nonatomic, strong) IBOutlet UIActivityIndicatorView *indicator;//strong because titleView is cleared when hidden
@property (nonatomic, strong) IBOutlet UIPageControl *wordsPageControl;//strong because i am removing it and don't want it to go away
- (IBAction)pageControlChanged:(id)sender;

- (IBAction)tap:(UITapGestureRecognizer *)sender;
@property (nonatomic, weak) IBOutlet UILabel *guessLabel;
@property (nonatomic, strong) NSString *letter;

@property (nonatomic) BOOL computerThought;

@property (nonatomic, weak) IBOutlet HMDrawerView *drawerView;//draws a hangman

@end
