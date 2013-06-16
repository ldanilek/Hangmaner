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

@interface HMViewController () <UITableViewDataSource, UITableViewDelegate, GuessDelegateProtocol>

@property (strong, nonatomic) HMObject *hangman;

@end

@implementation HMViewController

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
    //[self.wordsTable flashScrollIndicators];
    //[self.lettersTable flashScrollIndicators];
}

- (void)viewDidLoad
{
    self.hangman = [HMObject hangmanWithConfiguration:@"----"];
    [super viewDidLoad];
	// Do any additional setup after loading the view, typically from a nib.
}

- (void)setHangman:(HMObject *)hangman {
    _hangman = hangman;
    self.hangmanLabel.text = hangman.hangman;
    [self.indicator startAnimating];
    [hangman loadWithCompletion:^{
        [self.wordsTable reloadData];
        [self.lettersTable reloadData];
        [self.wordsTable flashScrollIndicators];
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
    return tableView==self.wordsTable? @"Possible words" : @"Best letters";
}

- (int)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (!self.hangman.hasLoaded) {
        return 0;
    }
    return tableView==self.wordsTable? [self.hangman words].count : [self.hangman bestLetters].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hi"];
    if (self.hangman.hasLoaded) {
        if (tableView==self.wordsTable) {
            cell.textLabel.text = [self.hangman words][indexPath.row];
        } else {
            NSString *letter = [self.hangman bestLetters][indexPath.row];
            cell.textLabel.text = [NSString stringWithFormat:@"%@ (%d%%)",letter, [self.hangman percentForLetter:letter]];
        }
    }
    
    return cell;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.destinationViewController isKindOfClass:[HMGuessViewController class]]) {
        [segue.destinationViewController setHangmanText:self.hangmanLabel.text];
        if ([self.lettersTable indexPathForSelectedRow]) {
            [segue.destinationViewController setLetter:[self.hangman bestLetters][[self.lettersTable indexPathForSelectedRow].row]];
        }
    }
    if ([segue.destinationViewController respondsToSelector:@selector(setDelegate:)]) {
        [segue.destinationViewController setDelegate:self];
    }
}

@end
