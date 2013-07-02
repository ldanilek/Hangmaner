//
//  HMViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMObject.h"
#import "HMViewController.h"
#import "HMGuessViewController.h"

@interface HMViewController () <UITableViewDataSource, UITableViewDelegate, GuessDelegateProtocol, UIScrollViewDelegate>

@property (strong, nonatomic) HMObject *hangman;
@property (strong, nonatomic) NSArray *wordsTableViews;

@end

@implementation HMViewController

- (IBAction)pageControlChanged:(UIPageControl *)sender {
    [self.wordsScrollView scrollRectToVisible:CGRectMake(self.wordsScrollView.frame.size.width*sender.currentPage, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) animated:YES];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView==self.wordsScrollView) {
        self.wordsPageControl.currentPage=scrollView.contentOffset.x/scrollView.frame.size.width;
    }
}

- (NSArray *)wordsTableViews {
    if (!_wordsTableViews) {
        NSMutableArray *tableViews = [NSMutableArray array];
        for (int i=0; i<self.hangman.possibles.count; i++) {
            UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectMake(i*self.wordsScrollView.frame.size.width, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) style:UITableViewStylePlain];
            tableView.dataSource=self;
            tableView.delegate=self;
            [self.wordsScrollView addSubview:tableView];
            [self.wordsScrollView setContentSize:CGSizeMake(self.wordsScrollView.frame.size.width*(i+1), self.wordsScrollView.frame.size.height)];
            [tableViews addObject:tableView];
            
            self.self.self.wordsPageControl.numberOfPages=i+1;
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

- (void)guesser:(HMGuessViewController *)guess completedWithGuesses:(NSSet *)guesses newHangman:(NSString *)hangmanText {
    self.hangman = [HMObject hangmanWithConfiguration:hangmanText guessedLetters:[self.hangman.guessedLetters setByAddingObjectsFromSet:guesses]];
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
    self.hangman = [HMObject hangmanWithConfiguration:@"--- ---- -- ----"];
    [super viewDidLoad];
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)setHangman:(HMObject *)hangman {
    HMObject *oldHangman = _hangman;
    _hangman = hangman;
    self.hangmanLabel.text = hangman.hangman;
    if (![oldHangman sameWordLengthsAsHangman:hangman]) {
        [self.wordsTableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.wordsTableViews=nil;
    }
    self.pageControl.numberOfPages = hangman.lettersGuessedWrong.count;
    
    [self.indicator startAnimating];
    [hangman loadWithCompletion:^{
        for (UITableView *tableView in self.wordsTableViews) {
            [tableView reloadData];
        }
        [self.lettersTable reloadData];
        [self.wordsScrollView flashScrollIndicators];
        [self.lettersTable flashScrollIndicators];
        [self.indicator stopAnimating];
    }];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (!self.hangman.hasLoaded) {
        return tableView==self.lettersTable? @"Best letters":@"Possible words";
    }
    if (tableView==self.lettersTable){
        return (self.hangman.bestLetters.count>1?@"Best letters":@"Best letter");
    } else {
        int count = [self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
        return count>1?[NSString stringWithFormat:@"Possible words (%d)", count]:@"Possible word";
    };
}

- (int)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (!self.hangman.hasLoaded) {
        return 0;
    }
    return tableView==self.lettersTable? [self.hangman bestLetters].count : [self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hi"];
    if (self.hangman.hasLoaded) {
        if (tableView==self.lettersTable) {
            NSString *letter = [self.hangman bestLetters][indexPath.row];
            cell.textLabel.text = [NSString stringWithFormat:@"%@ (%d%%)",letter, [self.hangman percentForLetter:letter]];
            
        } else {
            cell.textLabel.text = [self.hangman possibles][[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
        }
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView==self.lettersTable) {
        [self performSegueWithIdentifier:@"guess" sender:nil];
    } else {
        [tableView deselectRowAtIndexPath:[tableView indexPathForSelectedRow] animated:YES];
        NSString *word = self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
        if ([UIReferenceLibraryViewController dictionaryHasDefinitionForTerm:word]) {
            UIReferenceLibraryViewController *vc = [[UIReferenceLibraryViewController alloc] initWithTerm:word];
            [self presentViewController:vc animated:YES completion:^{
                ;
            }];
        }
    }
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.destinationViewController isKindOfClass:[HMGuessViewController class]]) {
        [segue.destinationViewController setHangmanText:self.hangmanLabel.text];
        if ([self.lettersTable indexPathForSelectedRow]) {
            [segue.destinationViewController setLetter:[self.hangman bestLetters][[self.lettersTable indexPathForSelectedRow].row]];
            [self.lettersTable deselectRowAtIndexPath:[self.lettersTable indexPathForSelectedRow] animated:YES];
        }
    }
    if ([segue.destinationViewController respondsToSelector:@selector(setDelegate:)]) {
        [segue.destinationViewController setDelegate:self];
    }
}

@end
