//
//  HMSettingsViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/13/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMSettingsViewController.h"
#import "HMSettings.h"

@interface HMSettingsViewController ()

@end

@implementation HMSettingsViewController

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return 1;
}

- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    return 4;
}

- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component {
    switch (row) {
        case HMKeyboardDvorak:
            return @"Dvorak";
            break;
            
        case HMKeyboardAlphabet:
            return @"Alphabet";
            break;
            
        case HMKeyboardQwerty:
            return @"Qwerty";
            break;
            
        case HMKeyboardColemak:
            return @"Colemak";
            break;
            
        default:
            return nil;
            break;
    }
}

- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    [HMSettings setKeyboardLayout:(HMKeyboardLayout)row];
}

- (IBAction)back:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (IBAction)displayStatsChanged:(UISwitch *)sender {
    [HMSettings setDisplayStats:sender.isOn];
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
    [self.picker selectRow:[HMSettings keyboardLayout] inComponent:0 animated:NO];
    self.picker.accessibilityIdentifier = @"keyboardLayoutPicker";
    self.displayStatsSwitch.on = [HMSettings displayStats];
    self.displayStatsSwitch.accessibilityIdentifier = @"displayStatsSwitch";
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
