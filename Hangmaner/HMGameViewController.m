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

@interface HMGameViewController () 

@property (strong, nonatomic) HMObject *hangman;
@property (strong, nonatomic) NSArray *wordsTableViews;
@property (weak, nonatomic) IBOutlet UITableView *computerWordsTableView;

@property (atomic) BOOL parCalculated;
@property (atomic) int par;

@end

@implementation HMGameViewController

#pragma mark - KeyboardDataSource

- (BOOL)letterWasGuessedRight:(NSString *)letter {
    return [self.hangman.lettersGuessedRight containsObject:[letter lowercaseString]];
}

- (BOOL)letterWasGuessedWrong:(NSString *)letter {
    return [self.hangman.lettersGuessedWrong containsObject:[letter lowercaseString]];
}

- (BOOL)hasLoaded {
    return [self.hangman hasLoaded];
}

- (int)percentageForLetter:(NSString *)letter {
    if (![self.hangman hasLoaded]) {
        return 100;
    }
    return [self.hangman percentForLetter:[letter lowercaseString]];
}

- (BOOL)letterIsBest:(NSString *)letter {
    if (![self.hangman hasLoaded]) {
        return NO;
    }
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
            
        case HMKeyboardColemak:
        {
            switch (row) {
                case 0:
                    return @[@"Q", @"W", @"F", @"P", @"G", @"J", @"L", @"U", @"Y"];
                    break;
                    
                case 1:
                    return @[@"A", @"R", @"S", @"T", @"D", @"H", @"N", @"E", @"I", @"O"];
                    break;
                    
                case 2:
                    return @[@"Z", @"X", @"C", @"V", @"B", @"K", @"M"];
                    break;
                    
                default:
                    return nil;
                    break;
            }
        }
            break;
            
        case HMKeyboardAlphabet:
        {
            switch (row) {
                case 0:
                    return @[@"A", @"B", @"C", @"D", @"E", @"F", @"G", @"H", @"I"];
                    break;
                    
                case 1:
                    return @[@"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R"];
                    break;
                    
                case 2:
                    return @[@"S", @"T", @"U", @"V", @"W", @"X", @"Y", @"Z"];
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
    int max = 0;
    for (int row=0; row<[self rowCount]; row++) {
        max = (int)MAX(max, [self lettersForRow:row].count);
    }
    return max;
}

- (int)rowCount {
    return 3;
}

- (BOOL)enableLetter:(NSString *)key {
    NSString *letter = [key lowercaseString];
    if (self.hangman.knownSolution) {
        if ([self.hangman.guessedLetters containsObject:letter]) {//if hangman is known, pressing on a guessed letter will do nothing
            return NO;
        }
        return !self.hangman.solved;
    } else {
        return (!self.hangman.solved)||[self.hangman.lettersGuessedRight containsObject:[letter lowercaseString]];//not yet solved or correcting mistake
    }
}

#pragma mark - HMKeyboardDelegate

- (void)keyPressed:(NSString *)key {
    self.letter=[key lowercaseString];
}

#pragma mark - Boring Stuff

- (IBAction)tap:(UITapGestureRecognizer *)sender {
    CGPoint point = [sender locationInView:sender.view];
    CGFloat x = point.x;
    CGFloat widthOfALetter = [@"-" sizeWithAttributes:@{NSFontAttributeName: [(UILabel *)sender.view font]}].width;
    double letters = [[(UILabel *)sender.view text] length];
    double middleOfLetters = letters/2;
    CGFloat middle = sender.view.bounds.size.width/2;
    CGFloat toMiddle = x-middle;
    int letterIndexTapped = toMiddle/widthOfALetter + middleOfLetters;
    if (letterIndexTapped<0 || letterIndexTapped>=letters) {
        return;
    }
    
    NSString *letter = [self.hangmanLabel.text substringWithRange:NSMakeRange(letterIndexTapped, 1)];
    
    if ([letter isEqualToString:WORD_SEPARATOR]) {
        return;//tapped space
    }
    //count preceding spaces
    int spaceCount = 0;
    int indexChecking = letterIndexTapped;
    while (indexChecking>0) {
        indexChecking--;//this is first because a space cannot be tapped
        if ([[self.hangmanLabel.text substringWithRange:NSMakeRange(indexChecking, 1)] isEqualToString:WORD_SEPARATOR]) {
            spaceCount++;
        }
    }
    int wordIndex = spaceCount;
    NSString *wordTapped = self.hangman.words[wordIndex];
    
    void(^defineOrScroll)(void) = ^(void) {
        if ([wordTapped rangeOfString:PLACEHOLDER].length!=1) {//define
            if ([UIReferenceLibraryViewController dictionaryHasDefinitionForTerm:wordTapped]) {
                UIReferenceLibraryViewController *dict = [[UIReferenceLibraryViewController alloc] initWithTerm:wordTapped];
                [self presentViewController:dict animated:YES completion:nil];
            }
        } else {
            //scroll to word's possibles table
            [self.wordsScrollView scrollRectToVisible:CGRectMake(self.wordsScrollView.frame.size.width*wordIndex, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) animated:YES];
            self.wordsPageControl.currentPage=wordIndex;
        }
    };
    
    if (self.letter && !self.hangman.knownSolution) {
        BOOL changed = NO;
        if ([letter isEqualToString:self.letter]) {
            [self setAttributedStringForWord:[[self.hangmanLabel.text substringToIndex:letterIndexTapped] stringByAppendingString:[PLACEHOLDER stringByAppendingString:[self.hangmanLabel.text substringFromIndex:letterIndexTapped+1]]] inLabel:nil font:nil];
            changed=YES;
        } else if ([PLACEHOLDER isEqualToString:letter]) {
            [self setAttributedStringForWord:[[self.hangmanLabel.text substringToIndex:letterIndexTapped] stringByAppendingString:[self.letter stringByAppendingString:[self.hangmanLabel.text substringFromIndex:letterIndexTapped+1]]] inLabel:nil font:nil];
            changed=YES;
        } else {
            defineOrScroll();
        }
        if ([wordTapped rangeOfString:PLACEHOLDER].length==1) {
            defineOrScroll();
        }
        if (changed) {
            self.hangman.hangman=self.hangmanLabel.text;
            self.hangman=self.hangman;
        }
        
    } else {
        //find out what word was tapped and if word is completed, display definition.
        //also scroll to possiblewordtable for word tapped
        
        defineOrScroll();
    }
}

- (void)setLetter:(NSString *)letter {
    if (_letter) {
        [self.hangman guessLetter:_letter];
    }
    _letter=letter;
    if (letter) {
        BOOL hasBeenGuessed = [self.hangman.guessedLetters containsObject:letter];//correcting mistake
        if (!hasBeenGuessed) [self.hangman guessLetter:letter];
        if (!self.hangman.knownSolution) {
            self.guessLabel.text=[NSString stringWithFormat:@"Where are the %@'s?", letter];
        }
        if (!hasBeenGuessed) self.hangman=self.hangman;//reload unless preparing for a correction
        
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
    self.keyboardView.displaysStats=[HMSettings displayStats]&&!self.computerThought;
    self.wordsScrollView.hidden=(self.computerThought || ![HMSettings displayStats]);
    if (self.computerThought||![HMSettings displayStats]){
        [self.wordsPageControl removeFromSuperview];
    }
    else if (!self.wordsPageControl.superview) {
        [self.view addSubview:self.wordsPageControl];
    }
    [self.keyboardView reloadData];
    [super viewWillAppear:animated];
    [self changeHangmanLabelSize];
    if ([HMSettings displayStats] && !self.computerThought) {
        [self.indicator startAnimating];
        [self.wordsTableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.wordsTableViews=nil;
        [self.hangman loadWithCompletion:^{
            for (UITableView *tableView in self.wordsTableViews) {
                [tableView reloadData];
            }
            for (UITableView *view in self.wordsTableViews) {
                [view flashScrollIndicators];
            }
            [self.wordsScrollView flashScrollIndicators];
            [self.indicator stopAnimating];
            [self.keyboardView reloadData];
            
            self.title=[NSString stringWithFormat:@"%g", [self.hangman allPhraseCount]];
        }];
    }
    if (!self.computerThought) {
        self.title=nil;
    }
}

- (NSArray *)wordsTableViews {
    if (!_wordsTableViews) {
        _wordsTableViews = [NSArray array];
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
            _wordsTableViews = [_wordsTableViews arrayByAddingObject:tableView];
            [self.wordsScrollView addSubview:tableView];
            [self.wordsScrollView setContentSize:CGSizeMake(tableViewWidth*(i+1), self.wordsScrollView.frame.size.height)];
            
            self.self.self.wordsPageControl.numberOfPages=i*pagesPerTable+1;
        }
        self.wordsScrollView.pagingEnabled=YES;
        self.wordsScrollView.delegate=self;
        self.wordsScrollView.showsHorizontalScrollIndicator=NO;
        self.wordsScrollView.showsVerticalScrollIndicator=NO;
    }
    return _wordsTableViews;
}

- (void)newGame:(HMNewGameViewController *)game startedWithHangman:(HMObject *)hangman createdByComputer:(BOOL)computer {
    self.parCalculated=NO;
    [self dismissViewControllerAnimated:YES completion:^{
        self.computerThought=computer;
        self.keyboardView.displaysStats=(!computer && [HMSettings displayStats]);
        self.wordsScrollView.hidden=(computer || ![HMSettings displayStats]);
        if (computer||![HMSettings displayStats]){
            [self.wordsPageControl removeFromSuperview];
        }
        else {
            [self.view addSubview:self.wordsPageControl];
        }
        self.hangmanLabel.superview.hidden=computer;
        self.computerWordsTableView.hidden=!computer;
        if (computer) {
            self.title=nil;
            [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
                NSString *start = hangman.knownSolution;
                int par = (int)[HMObject parForPhrase:start];//this takes a while
                if ([self.hangman.knownSolution isEqualToString:start]) {//a new game might have started in the meantime with a different par
                    self.par=par;
                    self.parCalculated=YES;
                    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                        [self updateParLabel];
                    }];
                }
            }];
        }
        
        self.letter=nil;
        self.hangman=hangman;
    }];
}

- (void)updateParLabel {
    if (self.parCalculated && self.par>=0) {
        self.title=[NSString stringWithFormat:@"%d (par %d)", (int)self.hangman.guessedLetters.count, self.par];
    } else {
        self.title=[NSString stringWithFormat:@"%d", (int)self.hangman.guessedLetters.count];
    }
}

- (void)changeHangmanLabelSize {
    CGFloat textWidth = [self.hangmanLabel.text sizeWithAttributes:@{NSFontAttributeName: self.hangmanLabel.font}].width;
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
    self.keyboardView.displaysStats=[HMSettings displayStats];
    
    [self.drawerView removeAllParts];
    self.hangman = [HMObject blankHangmanWithWords:[HMObject randomSpecialPhrase]];
    [self.hangmanLabel addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)]];
    self.guessLabel.text=nil;
    
    UIActivityIndicatorView *indicator = self.indicator;
    [indicator removeFromSuperview];
    [self.navigationController.navigationBar addSubview:indicator];
    indicator.center=CGPointMake(self.navigationController.navigationBar.bounds.size.width/2, self.navigationController.navigationBar.bounds.size.height/2);
    
    [super viewDidLoad];
	// Do any additional setup after loading the view, typically from a nib.
}

//label can be nil, default is for hangmanlabel. font can be nil, default is label's font
- (void)setAttributedStringForWord:(NSString *)word inLabel:(UILabel *)label font:(UIFont *)font {
    if (!label) {
        label=self.hangmanLabel;
    }
    if (!font) {
        font=label.font;
    }
    
    if ([label respondsToSelector:@selector(setAttributedText:)]) {
        NSMutableAttributedString *attributedWord = [[NSMutableAttributedString alloc] initWithString:word attributes:@{ NSFontAttributeName : font, NSForegroundColorAttributeName : [UIColor blackColor]}];
        for (NSRange range=NSMakeRange(0, 1); range.location<word.length; range.location++) {
            NSString *character = [word substringWithRange:range];
            if ([character isEqualToString:PLACEHOLDER]) {
                [attributedWord removeAttribute:NSForegroundColorAttributeName range:range];
                [attributedWord addAttributes:@{NSForegroundColorAttributeName: [UIColor redColor]} range:range];
            } else if ([character isEqualToString:self.letter]) {
                [attributedWord removeAttribute:NSForegroundColorAttributeName range:range];
                [attributedWord addAttributes:@{NSForegroundColorAttributeName: [UIColor blueColor]} range:range];
            }
        }
        label.attributedText=[attributedWord copy];
    }
    
    else {
        label.font=font;
        label.text=word;
    }
}

- (void)setHangman:(HMObject *)hangman {
    HMObject *oldHangman = _hangman;
    _hangman = hangman;
    [self setAttributedStringForWord:hangman.hangman inLabel:self.hangmanLabel font:self.hangmanLabel.font];
    
    [self.drawerView setPartCount:(int)hangman.lettersGuessedWrong.count];
    
    if (!self.computerThought) {
        
        self.title=nil;
        
        if ([HMSettings displayStats]) {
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
                
                self.title=[NSString stringWithFormat:@"%g", [hangman allPhraseCount]];
            }];
        }
        
    } else {
        [self.computerWordsTableView reloadData];
        [self.computerWordsTableView flashScrollIndicators];
        [self updateParLabel];
    }
    
    [self changeHangmanLabelSize];//centers also
    [self.keyboardView reloadData];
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
    if (self.computerWordsTableView==tableView) {
        return nil;//self.hangman.words.count>1?@"Words":@"Word";
    }
    if (!self.hangman.hasLoaded) {
        return @"Possible words";
    }
    int count = (int)[self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
    return count>1?(self.wordsTableViews.count>1?[NSString stringWithFormat:@"Possible words (%d)", count]:@"Possible words"):@"Possible word";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView==self.computerWordsTableView) {
        return (int)self.hangman.words.count;
    }
    if (!self.hangman.hasLoaded) {
        return 0;
    }
    return [self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hi"];
    if (tableView==self.computerWordsTableView) {
        //cell.textLabel.text=self.hangman.words[indexPath.row];
        NSString *word = self.hangman.words[indexPath.row];
        UIFont *font = [self.hangmanLabel.font fontWithSize:cell.textLabel.font.pointSize];
        
        [self setAttributedStringForWord:word inLabel:cell.textLabel font:font];
        cell.textLabel.textAlignment=NSTextAlignmentCenter;
        
    } else if (self.hangman.hasLoaded) {
        NSArray *possibles = [self.hangman possibles][[self.wordsTableViews indexOfObject:tableView]];
        if (indexPath.row<possibles.count) {
            //cell.textLabel.text = possibles[indexPath.row];
            [self setAttributedStringForWord:possibles[indexPath.row] inLabel:cell.textLabel font:[self.hangmanLabel.font fontWithSize:cell.textLabel.font.pointSize]];
        }
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *word;
    if (tableView==self.computerWordsTableView) {
        word = self.hangman.words[indexPath.row];
        if ([word rangeOfString:PLACEHOLDER].length==1) {
            word=nil;
        }
    } else {
        word = self.hangman.possibles[[self.wordsTableViews indexOfObject:tableView]][indexPath.row];
    }
    if (word && [UIReferenceLibraryViewController dictionaryHasDefinitionForTerm:word]) {
        UIReferenceLibraryViewController *vc = [[UIReferenceLibraryViewController alloc] initWithTerm:word];
        [self presentViewController:vc animated:YES completion:^{
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
        }];
    } else {
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
    }
}

- (BOOL)tableView:(UITableView *)tableView shouldShowMenuForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView==self.computerWordsTableView) {
        return [self.hangman.words[indexPath.row] rangeOfString:PLACEHOLDER].length!=1;
    }
    return YES;
}

- (BOOL)tableView:(UITableView *)tableView canPerformAction:(SEL)action forRowAtIndexPath:(NSIndexPath *)indexPath withSender:(id)sender {
    NSString *sel = NSStringFromSelector(action);
    return [sel isEqualToString:@"copy:"];
}

- (void)tableView:(UITableView *)tableView performAction:(SEL)action forRowAtIndexPath:(NSIndexPath *)indexPath withSender:(id)sender {
    NSString *word = [tableView cellForRowAtIndexPath:indexPath].textLabel.text;
    [self copy:word];
}

- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView==self.computerWordsTableView) {
        return [self.hangman.words[indexPath.row] rangeOfString:PLACEHOLDER].length!=1;
    }
    return YES;
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return @"None";
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    id delegateResponder;
    if ([segue.destinationViewController isKindOfClass:[UINavigationController class]]) {
        UIViewController *controller = [[segue.destinationViewController viewControllers] lastObject];
        if ([controller respondsToSelector:@selector(setDelegate:)]) {
            delegateResponder=controller;
        }
    } else if ([segue.destinationViewController respondsToSelector:@selector(setDelegate:)]) {
        delegateResponder=segue.destinationViewController;
    }
    [(HMNewGameViewController *)delegateResponder setDelegate:self];
}

- (void)copy:(id)sender {
    [[UIPasteboard generalPasteboard] setString:sender];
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

@end
