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
#import "HMGuessViewController.h"

@interface HMGameViewController () <UITableViewDataSource, UITableViewDelegate, GuessDelegateProtocol, UIScrollViewDelegate>

@property (strong, nonatomic) HMObject *hangman;
@property (strong, nonatomic) NSArray *wordsTableViews;

@end

@implementation HMGameViewController

#pragma mark - KeyboardDataSource

- (BOOL)letterWasGuessedRight:(NSString *)letter {
    return [self.hangman.lettersGuessedRight containsObject:letter];
}

- (BOOL)letterWasGuessedWrong:(NSString *)letter {
    return [self.hangman.lettersGuessedWrong containsObject:letter];
}

- (int)percentageForLetter:(NSString *)letter {
    return [self.hangman percentForLetter:letter];
}

- (NSString *)bestLetter {
    return self.hangman.bestLetter;
}

- (NSArray *)lettersForRow:(int)row {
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

- (int)maxColumnCount {
    return 10;
}

- (int)rowCount {
    return 3;
}

#pragma mark - HMKeyboardDelegate

- (void)keyPressed:(NSString *)key {
    
}

#pragma mark - Boring Stuff

- (IBAction)pageControlChanged:(UIPageControl *)sender {
    [self.wordsScrollView scrollRectToVisible:CGRectMake(self.wordsScrollView.frame.size.width*sender.currentPage, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) animated:YES];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView==self.wordsScrollView) {
        double page = nearbyint(scrollView.contentOffset.x/scrollView.frame.size.width*10)/10.0;
        self.wordsPageControl.currentPage=page+.5;
    }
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
        self.hangman=hangman;
    }];
}

- (void)guesser:(HMGuessViewController *)guess completedWithHangman:(HMObject *)hangman {
    self.hangman = hangman;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    int times = (int)[[NSDate date] timeIntervalSince1970]%10000;
    for (int date=0; date<times; date++) {
        rand();
    }
    //[self.wordsTable flashScrollIndicators];
    //[self.lettersTable flashScrollIndicators];
}

- (void)viewDidLoad
{
    self.pageControl.numberOfPages=0;
    self.hangman = [HMObject blankHangmanWithWords:@"deep thought"];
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
        //[self.lettersTable reloadData];
        for (UITableView *view in self.wordsTableViews) {
            [view flashScrollIndicators];
        }
        [self.wordsScrollView flashScrollIndicators];
        //[self.lettersTable flashScrollIndicators];
        [self.indicator stopAnimating];
        
        self.possibilitiesCountLabel.text=[NSString stringWithFormat:@"%g", [hangman allPhraseCount]];
    }];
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
    //if (tableView==self.lettersTable){
    //    return (self.hangman.bestLetters.count>1?@"Best letters":@"Best letter");
    //} else {
        int count = [self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
        return count>1?(self.wordsTableViews.count>1?[NSString stringWithFormat:@"Possible words (%d)", count]:@"Possible words"):@"Possible word";
    //}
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
        //if (tableView==self.lettersTable) {
        //    NSString *letter = [self.hangman bestLetters][indexPath.row];
        //    cell.textLabel.text = [NSString stringWithFormat:@"%@ (%d%%)",letter, [self.hangman percentForLetter:letter]];
            
        //} else {
            cell.textLabel.text = [self.hangman possibles][[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
        //}
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    /*if (tableView==self.lettersTable) {
        if (self.hangman.knownSolution) {
            [self.hangman guessLetter:[self.hangman bestLetters][indexPath.row]];
            self.hangman=self.hangman;
        } else {
            [self performSegueWithIdentifier:@"guess" sender:nil];
        }
    } else {*/
        [tableView deselectRowAtIndexPath:[tableView indexPathForSelectedRow] animated:YES];
        NSString *word = self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
        if ([UIReferenceLibraryViewController dictionaryHasDefinitionForTerm:word]) {
            UIReferenceLibraryViewController *vc = [[UIReferenceLibraryViewController alloc] initWithTerm:word];
            [self presentViewController:vc animated:YES completion:^{
                ;
            }];
        }
    //}
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return @"None";
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.destinationViewController isKindOfClass:[HMGuessViewController class]]) {
        [(HMGuessViewController *)segue.destinationViewController setHangman:[self.hangman copy]];
        /*if ([self.lettersTable indexPathForSelectedRow]) {
            [segue.destinationViewController setLetter:[self.hangman bestLetters][[self.lettersTable indexPathForSelectedRow].row]];
            [self.lettersTable deselectRowAtIndexPath:[self.lettersTable indexPathForSelectedRow] animated:YES];
        }*/
    }
    if ([segue.destinationViewController respondsToSelector:@selector(setDelegate:)]) {
        [segue.destinationViewController setDelegate:self];
    }
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return !self.hangman.knownSolution && (/*tableView==self.lettersTable || */tableView==[self.wordsTableViews lastObject]);
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        /*if (tableView==self.lettersTable) {
            NSString *letter = [self.hangman bestLetters][indexPath.row];
            self.hangman=[HMObject hangmanWithConfiguration:self.hangman.hangman guessedLetters:[self.hangman.guessedLetters setByAddingObject:letter] knownSolution:self.hangman.knownSolution];
        } else {*/
            [self.hangman guessLetter:[tableView cellForRowAtIndexPath:indexPath].textLabel.text];
            self.hangman=self.hangman;
        //}
        
    }
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }
}

@end
