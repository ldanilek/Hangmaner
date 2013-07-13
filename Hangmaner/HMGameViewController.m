//
//  HMGameViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/2/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMGameViewController.h"


#import "HMObject.h"
#import "HMGameViewController.h"

@interface HMGameViewController () <UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate>

@property (strong, nonatomic) HMObject *hangman;
@property (strong, nonatomic) NSArray *wordsTableViews;

@end

@implementation HMGameViewController

#pragma mark - KeyboardDataSource

- (BOOL)letterWasGuessedRight:(NSString *)letter {
    return [self.hangman.lettersGuessedRight containsObject:[letter lowercaseString]];
}

- (BOOL)letterWasGuessedWrong:(NSString *)letter {
    return [self.hangman.lettersGuessedWrong containsObject:[letter lowercaseString]];
}

- (int)percentageForLetter:(NSString *)letter {
    return [self.hangman percentForLetter:[letter lowercaseString]];
}

- (BOOL)letterIsBest:(NSString *)letter {
    int percentage = [self percentageForLetter:letter];
    if (!percentage) {
        return NO;
    }
    return percentage==[self percentageForLetter:self.hangman.bestLetter];
}

- (NSArray *)lettersForRow:(int)row {
    switch (self.keyboardView.layout) {
        case HMKeyboardQwerty:
        {
            switch (row) {
                case 0:
                    return @[@"Q", @"W", @"E", @"R", @"T", @"Y", @"U", @"I", @"O", @"P"];
                    break;
                    
                case 1:
                    return @[@"A", @"S", @"D", @"F", @"G", @"H", @"J", @"K", @"L"];
                    break;
                    
                case 2:
                    return @[@"Z", @"X", @"C", @"V", @"B", @"N", @"M"];
                    break;
                    
                default:
                    return nil;
                    break;
            }
        }
            break;
            
        case HMKeyboardDvorak:
        {
            switch (row) {
                case 0:
                    return @[@"P", @"Y", @"F", @"G", @"C", @"R", @"L"];
                    break;
                    
                case 1:
                    return @[@"A", @"O", @"E", @"U", @"I", @"D", @"H", @"T", @"N", @"S"];
                    break;
                    
                case 2:
                    return @[@"Q", @"J", @"K", @"X", @"B", @"M", @"W", @"V", @"Z"];
                    break;
                    
                default:
                    return nil;
                    break;
            }
        }
            break;
            
        default:
            return nil;
            break;
    }
    
}

- (int)maxColumnCount {
    return 10;
}

- (int)rowCount {
    return 3;
}

#pragma mark - HMKeyboardDelegate

- (void)keyPressed:(NSString *)key {
    self.letter=[key lowercaseString];
}

#pragma mark - Boring Stuff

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
        self.hangman.hangman=self.hangmanLabel.text;
        self.hangman=self.hangman;
    }
}

- (void)setLetter:(NSString *)letter {
    if (_letter) {
        [self.hangman guessLetter:_letter];
    }
    _letter=letter;
    if (letter) {
        [self.hangman guessLetter:letter];
        if (self.hangman.knownSolution) {
        } else {
            self.guessLabel.text=[NSString stringWithFormat:@"Where are the %@'s?", letter];
        }
        self.hangman=self.hangman;
    } else {
        self.guessLabel.text=nil;
    }
}

- (IBAction)pageControlChanged:(UIPageControl *)sender {
    [self.wordsScrollView scrollRectToVisible:CGRectMake(self.wordsScrollView.frame.size.width*sender.currentPage, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) animated:YES];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView==self.wordsScrollView) {
        double page = nearbyint(scrollView.contentOffset.x/scrollView.frame.size.width*10)/10.0;
        self.wordsPageControl.currentPage=page+.5;
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [self.keyboardView reloadData];
    [super viewWillAppear:animated];
}

- (NSArray *)wordsTableViews {
    if (!_wordsTableViews) {
        NSMutableArray *tableViews = [NSMutableArray array];
        int tableViewWidth = self.wordsScrollView.frame.size.width;
        double pagesPerTable = 1;
        if (tableViewWidth>500 && self.hangman.possibles.count>1) {
            tableViewWidth/=2;
            pagesPerTable/=2;
        }
        for (int i=0; i<self.hangman.possibles.count; i++) {
            UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectMake(i*tableViewWidth, 0, tableViewWidth, self.wordsScrollView.frame.size.height) style:UITableViewStylePlain];
            tableView.dataSource=self;
            tableView.delegate=self;
            [self.wordsScrollView addSubview:tableView];
            [self.wordsScrollView setContentSize:CGSizeMake(tableViewWidth*(i+1), self.wordsScrollView.frame.size.height)];
            [tableViews addObject:tableView];
            
            self.self.self.wordsPageControl.numberOfPages=i*pagesPerTable+1;
        }
        self.wordsScrollView.pagingEnabled=YES;
        self.wordsScrollView.delegate=self;
        self.wordsScrollView.showsHorizontalScrollIndicator=NO;
        self.wordsScrollView.showsVerticalScrollIndicator=NO;
        _wordsTableViews=[tableViews copy];
    }
    return _wordsTableViews;
}

- (void)newGame:(HMNewGameViewController *)game startedWithHangman:(HMObject *)hangman {
    [self dismissViewControllerAnimated:YES completion:^{
        self.letter=nil;
        self.hangman=hangman;
    }];
}

- (void)changeHangmanLabelSize {
    CGFloat textWidth = [self.hangmanLabel.text sizeWithFont:self.hangmanLabel.font].width;
    self.hangmanLabel.frame = CGRectMake(self.hangmanLabel.frame.origin.x, self.hangmanLabel.frame.origin.y, textWidth+10, self.hangmanLabel.frame.size.height);
    [(UIScrollView *)self.hangmanLabel.superview setContentSize:self.hangmanLabel.bounds.size];
    if (self.hangmanLabel.frame.size.width<=self.view.frame.size.width) {
        [(UIScrollView *)self.hangmanLabel.superview setContentOffset:CGPointMake((self.hangmanLabel.bounds.size.width-self.hangmanLabel.superview.bounds.size.width)/2,0) animated:NO];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    if (self.hangmanLabel.frame.size.width>self.view.frame.size.width) {
        [(UIScrollView *)self.hangmanLabel.superview flashScrollIndicators];
    }
}

- (void)viewDidLoad
{
    int times = (int)[[NSDate date] timeIntervalSince1970]%10000;
    for (int date=0; date<times; date++) {
        rand();
    }
    
    self.pageControl.numberOfPages=0;
    self.hangman = [HMObject blankHangmanWithWords:@"deep thought"];
    [self changeHangmanLabelSize];
    [self.hangmanLabel addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)]];
    
    [super viewDidLoad];
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)setHangman:(HMObject *)hangman {
    HMObject *oldHangman = _hangman;
    _hangman = hangman;
    self.hangmanLabel.text = hangman.hangman;
    
    self.pageControl.numberOfPages = hangman.lettersGuessedWrong.count;
    
    self.possibilitiesCountLabel.text=nil;
    [self.indicator startAnimating];
    [hangman loadWithCompletion:^{
        if (![oldHangman sameWordLengthsAsHangman:hangman]) {
            [self.wordsTableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
            self.wordsTableViews=nil;
        }
        for (UITableView *tableView in self.wordsTableViews) {
            [tableView reloadData];
        }
        for (UITableView *view in self.wordsTableViews) {
            [view flashScrollIndicators];
        }
        [self.wordsScrollView flashScrollIndicators];
        [self.indicator stopAnimating];
        [self.keyboardView reloadData];
        
        self.possibilitiesCountLabel.text=[NSString stringWithFormat:@"%g", [hangman allPhraseCount]];
    }];
    [self changeHangmanLabelSize];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    [self.hangman clearOutMemory];
    // Dispose of any resources that can be recreated.
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (!self.hangman.hasLoaded) {
        return /*tableView==self.lettersTable? @"Best letters":*/@"Possible words";
    }
    int count = [self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
    return count>1?(self.wordsTableViews.count>1?[NSString stringWithFormat:@"Possible words (%d)", count]:@"Possible words"):@"Possible word";
}

- (int)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (!self.hangman.hasLoaded) {
        return 0;
    }
    return /*tableView==self.lettersTable? [self.hangman bestLetters].count : */[self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hi"];
    if (self.hangman.hasLoaded) {
        cell.textLabel.text = [self.hangman possibles][[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {[tableView deselectRowAtIndexPath:[tableView indexPathForSelectedRow] animated:YES];
    NSString *word = self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
    if ([UIReferenceLibraryViewController dictionaryHasDefinitionForTerm:word]) {
        UIReferenceLibraryViewController *vc = [[UIReferenceLibraryViewController alloc] initWithTerm:word];
        [self presentViewController:vc animated:YES completion:^{
            ;
        }];
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return @"None";
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.destinationViewController respondsToSelector:@selector(setDelegate:)]) {
        [segue.destinationViewController setDelegate:self];
    }
}
/*
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return !self.hangman.knownSolution && tableView==[self.wordsTableViews lastObject];
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [self.hangman guessLetter:[tableView cellForRowAtIndexPath:indexPath].textLabel.text];
        self.hangman=self.hangman;
        
    }
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }
}
*/
/*
 - (void)viewDidLoad
 {
 if (self.hangman.knownSolution) {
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
 */

@end
