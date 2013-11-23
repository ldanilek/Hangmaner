//
//  HMSettingsViewController.h
//  Hangmaner
//
//  Created by Lee Danilek on 7/13/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface HMSettingsViewController : UIViewController <UIPickerViewDataSource, UIPageViewControllerDelegate>

- (IBAction)back:(id)sender;

@property (nonatomic, weak) IBOutlet UIPickerView *picker;

@property (nonatomic, weak) IBOutlet UISwitch *displayStatsSwitch;
- (IBAction)displayStatsChanged:(UISwitch *)sender;

@end
