//
//  HMGuessViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMGuessViewController.h"

#import "HMObject.h"

@interface HMGuessViewController () <UITextFieldDelegate, UITableViewDataSource, UITableViewDelegate>

@end

@implementation HMGuessViewController

- (IBAction)enterAndRepeat:(id)sender {
    if (self.letter.length) {
        self.hangman.guessedLetters = [self.hangman.guessedLetters setByAddingObject:self.letter];
        self.hangman.hangman=self.hangmanLabel.text;
        self.letter=nil;
        [self.guessedRight reloadData];
        [self.guessedWrong reloadData];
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
        NSString *letter = [self.hangmanLabel.text substringWithRange:NSMakeRange(letterIndexTapped, 1)];
        if ([letter isEqualToString:self.letter]) {
            self.hangmanLabel.text = [[self.hangmanLabel.text substringToIndex:letterIndexTapped] stringByAppendingString:[DEFAULT_PLACEHOLDER stringByAppendingString:[self.hangmanLabel.text substringFromIndex:letterIndexTapped+1]]];
        } else if ([PLACEHOLDERS containsObject:letter]) {
            self.hangmanLabel.text = [[self.hangmanLabel.text substringToIndex:letterIndexTapped] stringByAppendingString:[self.letter stringByAppendingString:[self.hangmanLabel.text substringFromIndex:letterIndexTapped+1]]];
        }
    }
}

- (void)setLetter:(NSString *)letter {
    if (_letter && ![self.hangman.guessedLetters containsObject:_letter]) {
        self.hangmanLabel.text = [self.hangmanLabel.text stringByReplacingOccurrencesOfString:_letter withString:DEFAULT_PLACEHOLDER];
    }
    _letter=letter;
    self.doneButton.enabled = letter!=nil;
    if (letter) self.guessLabel.text=[NSString stringWithFormat:@"Where are the %@'s?", letter];
    else self.guessLabel.text=nil;
}

- (IBAction)done:(id)sender {
    if (self.letter.length) {
        self.hangman.guessedLetters=[self.hangman.guessedLetters setByAddingObject:self.letter];
        self.hangman.hangman=self.hangmanLabel.text;
        [self.presentingViewController dismissViewControllerAnimated:YES completion:^{
            [self.delegate guesser:self completedWithHangman:self.hangman];
        }];
    }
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
    [self.guessedWrong flashScrollIndicators];
    [self.guessedRight flashScrollIndicators];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.hangmanLabel.text = self.hangman.hangman;
    CGFloat textWidth = [self.hangmanLabel.text sizeWithFont:self.hangmanLabel.font].width;
    self.hangmanLabel.frame = CGRectMake(self.hangmanLabel.frame.origin.x, self.hangmanLabel.frame.origin.y, textWidth+10, self.hangmanLabel.frame.size.height);
    [(UIScrollView *)self.hangmanLabel.superview setContentSize:self.hangmanLabel.bounds.size];
    if (self.hangmanLabel.frame.size.width<=self.view.frame.size.width) {
        [(UIScrollView *)self.hangmanLabel.superview setContentOffset:CGPointMake((self.hangmanLabel.bounds.size.width-self.hangmanLabel.superview.bounds.size.width)/2,0) animated:NO];
    }
    [self.guessField becomeFirstResponder];
    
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

#pragma mark - TableViews

- (NSArray *)guessedRightArray {
    return [[self.hangman.lettersGuessedRight allObjects] sortedArrayUsingComparator:^NSComparisonResult(NSString * obj1, NSString * obj2) {
        if ([obj1 isEqualToString:obj2]) {
            return NSOrderedSame;
        }
        if ([obj1 characterAtIndex:0]<[obj2 characterAtIndex:0]) {
            return NSOrderedAscending;
        }
        return NSOrderedDescending;
    }];
}

- (NSArray *)guessedWrongArray {
    return [[self.hangman.lettersGuessedWrong allObjects] sortedArrayUsingComparator:^NSComparisonResult(NSString * obj1, NSString * obj2) {
        if ([obj1 isEqualToString:obj2]) {
            return NSOrderedSame;
        }
        if ([obj1 characterAtIndex:0]<[obj2 characterAtIndex:0]) {
            return NSOrderedAscending;
        }
        return NSOrderedDescending;
    }];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"letter"];
    if (tableView==self.guessedRight) {
        cell.textLabel.text=[self guessedRightArray][indexPath.row];
    } else {
        cell.textLabel.text=[self guessedWrongArray][indexPath.row];
    }
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return @"None";
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return tableView==self.guessedRight? @"Guessed Right" : @"Guessed Wrong";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return tableView==self.guessedRight ? self.hangman.lettersGuessedRight.count:self.hangman.lettersGuessedWrong.count;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    self.letter = [tableView cellForRowAtIndexPath:indexPath].textLabel.text;
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

@end
