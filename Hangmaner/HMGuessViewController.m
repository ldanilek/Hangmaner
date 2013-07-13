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
@property (weak, nonatomic) IBOutlet UIButton *enterRepeat;
@property (nonatomic) int difficulty;
@property (nonatomic) BOOL difficultyCalculated;

@end

@implementation HMGuessViewController

- (IBAction)enterAndRepeat:(id)sender {
    if (self.letter.length) {
        self.hangman.guessedLetters = [self.hangman.guessedLetters setByAddingObject:self.letter];
        self.hangman.hangman=self.hangmanLabel.text;
        self.letter=nil;
        [self reloadFromHangman];
    }
}

- (void)reloadFromHangman {
    [self.guessedRight reloadData];
    [self.guessedWrong reloadData];
    [self.notGuessed reloadData];
    [self.guessedRight flashScrollIndicators];
    [self.guessedWrong flashScrollIndicators];
    [self.notGuessed flashScrollIndicators];
    self.hangmanLabel.text=self.hangman.hangman;
    if ([self.hangman solved]) {
        [self done:nil];
    }
}

- (IBAction)tap:(UITapGestureRecognizer *)sender {
    if (self.letter && !self.hangman.knownSolution) {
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
    if (letter) {
        if (self.hangman.knownSolution) {
            [self.hangman guessLetter:letter];
            [self reloadFromHangman];
        } else {
            self.guessLabel.text=[NSString stringWithFormat:@"Where are the %@'s?", letter];
        }
    } else {
        self.guessLabel.text=nil;
    }
}

- (IBAction)done:(id)sender {
    if (self.letter.length) {
        self.hangman.guessedLetters=[self.hangman.guessedLetters setByAddingObject:self.letter];
    }
    self.hangman.hangman=self.hangmanLabel.text;
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{
        [self.delegate guesser:self completedWithHangman:self.hangman];
    }];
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
    [self.notGuessed flashScrollIndicators];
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
    
    self.letter=self.letter;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(guessEntered:) name:UITextFieldTextDidChangeNotification object:self.guessField];
    if (self.hangman.knownSolution) {
        self.enterRepeat.hidden=YES;
        CGFloat yMoved = self.hangmanLabel.superview.frame.origin.y+self.hangmanLabel.superview.frame.size.height;
        CGFloat heightMoved = self.guessedRight.frame.size.height+(self.guessedRight.frame.origin.y-yMoved);
        self.guessedRight.frame=CGRectMake(self.guessedRight.frame.origin.x, yMoved, self.guessedRight.frame.size.width, heightMoved);
        self.guessedWrong.frame=CGRectMake(self.guessedWrong.frame.origin.x, yMoved, self.guessedWrong.frame.size.width, heightMoved);
        self.notGuessed.frame=CGRectMake(self.notGuessed.frame.origin.x, yMoved, self.notGuessed.frame.size.width, heightMoved);
        //calculate difficulty
        [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
            self.difficulty = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:self.hangman.knownSolution];
            self.difficultyCalculated=YES;
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                [self.guessedWrong reloadData];
            }];
        }];
    }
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
    [self.hangman clearOutMemory];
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
    } else if (tableView==self.guessedWrong) {
        cell.textLabel.text=[self guessedWrongArray][indexPath.row];
    } else if (tableView==self.notGuessed) {
        cell.textLabel.text=[self.hangman possibleLetters][indexPath.row];
    }
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return @"None";
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (tableView==self.notGuessed) {
        return @"Other";
    }
    NSString *difficulty = [NSString stringWithFormat:@"%d", self.difficulty];
    if ([difficulty hasPrefix:@"-"]) {
        difficulty = @"∞";
    }
    return tableView==self.guessedRight? /*[*/@"Right"/* stringByAppendingFormat:@": %d", self.guessedRightArray.count] */: (self.difficultyCalculated?[@"Wrong" stringByAppendingFormat:@": %d (par %@)", self.guessedWrongArray.count, difficulty]:[@"Wrong" stringByAppendingFormat:@": %d", self.guessedWrongArray.count]);
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return tableView==self.guessedRight ? self.hangman.lettersGuessedRight.count:(tableView==self.guessedWrong?self.hangman.lettersGuessedWrong.count:self.hangman.possibleLetters.count);
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    self.letter = [tableView cellForRowAtIndexPath:indexPath].textLabel.text;
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

@end
