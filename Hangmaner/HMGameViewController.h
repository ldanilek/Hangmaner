//
//  HMGameViewController.h
//  Hangmaner
//
//  Created by Lee Danilek on 7/2/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "HMNewGameViewController.h"

@interface HMGameViewController : UIViewController <NewGameDelegate>

@property (nonatomic, weak) IBOutlet UITableView *lettersTable;
@property (nonatomic, weak) IBOutlet UIScrollView *wordsScrollView;

@property (nonatomic, weak) IBOutlet UILabel *hangmanLabel;
@property (nonatomic, weak) IBOutlet UIActivityIndicatorView *indicator;
@property (nonatomic, weak) IBOutlet UIPageControl *pageControl;//for incorrect guesses
@property (nonatomic, weak) IBOutlet UIPageControl *wordsPageControl;
@property (nonatomic, weak) IBOutlet UILabel *possibilitiesCountLabel;
- (IBAction)pageControlChanged:(id)sender;

@end
