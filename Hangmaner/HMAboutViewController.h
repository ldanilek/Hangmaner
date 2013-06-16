//
//  HMAboutViewController.h
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface HMAboutViewController : UIViewController

- (IBAction)back:(id)sender;

@property (weak, nonatomic) IBOutlet UITextView *textView;

@end
