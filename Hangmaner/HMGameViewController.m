//
//  HMGameViewController.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/2/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMGameViewController.h"
#import "HMObject.h"

@interface HMGameViewController ()

@property (strong, nonatomic) HMObject *hangman;
@property (strong, nonatomic) NSArray *wordsTableViews;
@property (weak, nonatomic) IBOutlet UITableView *computerWordsTableView;

@property (atomic) BOOL parCalculated;
@property (atomic) int par;
@property (nonatomic) NSUInteger loadGeneration;
@property (nonatomic) CGSize lastLayoutSize;
@property (nonatomic) CGFloat lastSafeAreaBottom;
@property (nonatomic, strong) UIFont *baseHangmanFont;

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
    return percentage == [self percentageForLetter:self.hangman.bestLetter];
}

- (NSArray *)lettersForRow:(int)row {
    switch (self.keyboardView.layout) {
        case HMKeyboardQwerty:
        {
            switch (row) {
                case 0:
                    return @[@"Q", @"W", @"E", @"R", @"T", @"Y", @"U", @"I", @"O", @"P"];
                case 1:
                    return @[@"A", @"S", @"D", @"F", @"G", @"H", @"J", @"K", @"L"];
                case 2:
                    return @[@"Z", @"X", @"C", @"V", @"B", @"N", @"M"];
                default:
                    return nil;
            }
        }

        case HMKeyboardDvorak:
        {
            switch (row) {
                case 0:
                    return @[@"P", @"Y", @"F", @"G", @"C", @"R", @"L"];
                case 1:
                    return @[@"A", @"O", @"E", @"U", @"I", @"D", @"H", @"T", @"N", @"S"];
                case 2:
                    return @[@"Q", @"J", @"K", @"X", @"B", @"M", @"W", @"V", @"Z"];
                default:
                    return nil;
            }
        }

        case HMKeyboardColemak:
        {
            switch (row) {
                case 0:
                    return @[@"Q", @"W", @"F", @"P", @"G", @"J", @"L", @"U", @"Y"];
                case 1:
                    return @[@"A", @"R", @"S", @"T", @"D", @"H", @"N", @"E", @"I", @"O"];
                case 2:
                    return @[@"Z", @"X", @"C", @"V", @"B", @"K", @"M"];
                default:
                    return nil;
            }
        }

        case HMKeyboardAlphabet:
        {
            switch (row) {
                case 0:
                    return @[@"A", @"B", @"C", @"D", @"E", @"F", @"G", @"H", @"I"];
                case 1:
                    return @[@"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R"];
                case 2:
                    return @[@"S", @"T", @"U", @"V", @"W", @"X", @"Y", @"Z"];
                default:
                    return nil;
            }
        }

        default:
            return nil;
    }
}

- (int)maxColumnCount {
    int max = 0;
    for (int row = 0; row < [self rowCount]; row++) {
        max = (int)MAX(max, [self lettersForRow:row].count);
    }
    return max;
}

- (int)rowCount {
    return 3;
}

- (BOOL)enableLetter:(NSString *)key {
    if (!key.length) {
        return NO;
    }
    NSString *letter = [key lowercaseString];
    if (self.hangman.knownSolution) {
        if ([self.hangman.guessedLetters containsObject:letter]) {//if hangman is known, pressing on a guessed letter will do nothing
            return NO;
        }
        return !self.hangman.solved;
    } else {
        return (!self.hangman.solved) || [self.hangman.lettersGuessedRight containsObject:letter];//not yet solved or correcting mistake
    }
}

#pragma mark - HMKeyboardDelegate

- (void)keyPressed:(NSString *)key {
    self.letter = [key lowercaseString];
}

#pragma mark - Loading Indicator

- (void)showLoadingIndicator {
    self.navigationItem.titleView = self.indicator;
    [self.indicator startAnimating];
}

- (void)hideLoadingIndicator {
    [self.indicator stopAnimating];
    if (self.navigationItem.titleView == self.indicator) {
        self.navigationItem.titleView = nil;
    }
}

#pragma mark - Interaction

- (IBAction)tap:(UITapGestureRecognizer *)sender {
    UILabel *labelView = (UILabel *)sender.view;
    if (!labelView.text.length || !labelView.font) {
        return;
    }
    CGPoint point = [sender locationInView:labelView];
    CGFloat x = point.x;
    CGFloat widthOfALetter = [@"-" sizeWithAttributes:@{NSFontAttributeName: labelView.font}].width;
    if (widthOfALetter <= 0) {
        return;
    }
    double letters = (double)labelView.text.length;
    double middleOfLetters = letters / 2.0;
    CGFloat middle = labelView.bounds.size.width / 2.0;
    CGFloat toMiddle = x - middle;
    int letterIndexTapped = (int)floor(toMiddle / widthOfALetter + middleOfLetters);
    if (letterIndexTapped < 0 || letterIndexTapped >= (int)labelView.text.length) {
        return;
    }

    NSString *letter = [self.hangmanLabel.text substringWithRange:NSMakeRange(letterIndexTapped, 1)];

    if ([letter isEqualToString:WORD_SEPARATOR]) {
        return;//tapped space
    }
    //count preceding spaces
    int spaceCount = 0;
    int indexChecking = letterIndexTapped;
    while (indexChecking > 0) {
        indexChecking--;//this is first because a space cannot be tapped
        if ([[self.hangmanLabel.text substringWithRange:NSMakeRange(indexChecking, 1)] isEqualToString:WORD_SEPARATOR]) {
            spaceCount++;
        }
    }
    NSArray *words = self.hangman.words;
    if (spaceCount < 0 || spaceCount >= (int)words.count) {
        return;
    }
    int wordIndex = spaceCount;
    NSString *wordTapped = words[wordIndex];

    void(^defineOrScroll)(void) = ^(void) {
        if ([wordTapped rangeOfString:PLACEHOLDER].length != 1) {//define
            if ([UIReferenceLibraryViewController dictionaryHasDefinitionForTerm:wordTapped]) {
                UIReferenceLibraryViewController *dict = [[UIReferenceLibraryViewController alloc] initWithTerm:wordTapped];
                [self presentViewController:dict animated:YES completion:nil];
            }
        } else {
            //scroll to word's possibles table
            [self.wordsScrollView scrollRectToVisible:CGRectMake(self.wordsScrollView.frame.size.width * wordIndex, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) animated:YES];
            self.wordsPageControl.currentPage = wordIndex;
        }
    };

    if (self.letter && !self.hangman.knownSolution) {
        BOOL changed = NO;
        if ([letter isEqualToString:self.letter]) {
            NSString *updated = [[self.hangmanLabel.text substringToIndex:letterIndexTapped] stringByAppendingString:[PLACEHOLDER stringByAppendingString:[self.hangmanLabel.text substringFromIndex:letterIndexTapped + 1]]];
            [self setAttributedStringForWord:updated inLabel:nil font:nil];
            changed = YES;
        } else if ([PLACEHOLDER isEqualToString:letter]) {
            NSString *updated = [[self.hangmanLabel.text substringToIndex:letterIndexTapped] stringByAppendingString:[self.letter stringByAppendingString:[self.hangmanLabel.text substringFromIndex:letterIndexTapped + 1]]];
            [self setAttributedStringForWord:updated inLabel:nil font:nil];
            changed = YES;
        } else {
            defineOrScroll();
        }
        if ([wordTapped rangeOfString:PLACEHOLDER].length == 1) {
            defineOrScroll();
        }
        if (changed) {
            self.hangman.hangman = self.hangmanLabel.text;
            self.hangman = self.hangman;
        }
    } else {
        defineOrScroll();
    }
}

- (void)setLetter:(NSString *)letter {
    if (_letter && !self.hangman.knownSolution) {
        [self.hangman guessLetter:_letter];
    }
    _letter = letter;
    if (letter) {
        BOOL hasBeenGuessed = [self.hangman.guessedLetters containsObject:letter];//correcting mistake
        if (!hasBeenGuessed) {
            [self.hangman guessLetter:letter];
        }
        if (!self.hangman.knownSolution) {
            self.guessLabel.text = [NSString stringWithFormat:@"Where are the %@'s?", letter];
        }
        if (!hasBeenGuessed) {
            self.hangman = self.hangman;//reload unless preparing for a correction
        }
    } else {
        self.guessLabel.text = nil;
    }
}

- (IBAction)pageControlChanged:(UIPageControl *)sender {
    [self.wordsScrollView scrollRectToVisible:CGRectMake(self.wordsScrollView.frame.size.width * sender.currentPage, 0, self.wordsScrollView.frame.size.width, self.wordsScrollView.frame.size.height) animated:YES];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView == self.wordsScrollView && scrollView.frame.size.width > 0) {
        NSInteger page = (NSInteger)llround(scrollView.contentOffset.x / scrollView.frame.size.width);
        if (page >= 0 && page < self.wordsPageControl.numberOfPages) {
            self.wordsPageControl.currentPage = page;
        }
    }
}

#pragma mark - View Lifecycle & Layout

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.keyboardView.displaysStats = [HMSettings displayStats] && !self.computerThought;
    self.wordsScrollView.hidden = (self.computerThought || ![HMSettings displayStats]);
    if (self.computerThought || ![HMSettings displayStats]) {
        [self.wordsPageControl removeFromSuperview];
    } else if (!self.wordsPageControl.superview) {
        [self.view addSubview:self.wordsPageControl];
    }
    [self.keyboardView reloadData];
    [self changeHangmanLabelSize];
    if ([HMSettings displayStats] && !self.computerThought) {
        [self showLoadingIndicator];
        [self.wordsTableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.wordsTableViews = nil;
        NSUInteger generation = ++self.loadGeneration;
        HMObject *currentHangman = self.hangman;
        __weak typeof(self) weakSelf = self;
        [currentHangman loadWithCompletion:^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf || strongSelf.loadGeneration != generation || strongSelf.hangman != currentHangman) {
                return;
            }
            for (UITableView *tableView in strongSelf.wordsTableViews) {
                [tableView reloadData];
                [tableView flashScrollIndicators];
            }
            [strongSelf.wordsScrollView flashScrollIndicators];
            [strongSelf hideLoadingIndicator];
            [strongSelf.keyboardView reloadData];
            strongSelf.title = [NSString stringWithFormat:@"%g", [currentHangman allPhraseCount]];
        }];
    } else {
        [self hideLoadingIndicator];
    }
    if (!self.computerThought) {
        self.title = nil;
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize viewSize = self.view.bounds.size;
    CGFloat bottomInset = self.view.safeAreaInsets.bottom;
    if (CGSizeEqualToSize(viewSize, self.lastLayoutSize) && bottomInset == self.lastSafeAreaBottom) {
        return;
    }
    self.lastLayoutSize = viewSize;
    self.lastSafeAreaBottom = bottomInset;

    CGFloat width = viewSize.width;
    CGFloat height = viewSize.height;
    BOOL isPad = ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad);
    CGFloat keyboardHeight = isPad ? 329.0 : 141.0;

    // Keep keyboard above the home indicator safe area
    CGFloat keyboardY = height - bottomInset - keyboardHeight;
    self.keyboardView.frame = CGRectMake(0, keyboardY, width, keyboardHeight);

    CGFloat wordsTop = CGRectGetMaxY(self.hangmanLabel.superview.frame);
    CGFloat wordsHeight = MAX(0, keyboardY - wordsTop);
    self.wordsScrollView.frame = CGRectMake(0, wordsTop, width, wordsHeight);
    self.computerWordsTableView.frame = CGRectMake(0, 0, width, keyboardY);

    CGFloat pageControlHeight = 36.0;
    self.wordsPageControl.frame = CGRectMake(0, keyboardY - pageControlHeight, width, pageControlHeight);

    CGFloat drawerWidth = isPad ? 363.0 : 120.0;
    self.drawerView.frame = CGRectMake(width - drawerWidth, wordsTop, drawerWidth, wordsHeight);

    [self layoutWordsTableViews];
    [self changeHangmanLabelSize];
}

- (void)layoutWordsTableViews {
    if (!_wordsTableViews.count || self.wordsScrollView.bounds.size.width <= 0) {
        return;
    }
    CGFloat scrollWidth = self.wordsScrollView.bounds.size.width;
    CGFloat scrollHeight = self.wordsScrollView.bounds.size.height;
    CGFloat tableViewWidth = scrollWidth;
    double pagesPerTable = 1.0;
    if (tableViewWidth > 500 && _wordsTableViews.count > 1) {
        tableViewWidth /= 2.0;
        pagesPerTable /= 2.0;
    }
    for (NSUInteger i = 0; i < _wordsTableViews.count; i++) {
        UITableView *tableView = _wordsTableViews[i];
        tableView.frame = CGRectMake(i * tableViewWidth, 0, tableViewWidth, scrollHeight);
    }
    self.wordsScrollView.contentSize = CGSizeMake(tableViewWidth * _wordsTableViews.count, scrollHeight);
    self.wordsPageControl.numberOfPages = (NSInteger)ceil((_wordsTableViews.count - 1) * pagesPerTable) + 1;
}

- (NSArray *)wordsTableViews {
    if (!_wordsTableViews) {
        NSMutableArray *tables = [NSMutableArray array];
        for (NSUInteger i = 0; i < self.hangman.possibles.count; i++) {
            UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
            tableView.accessibilityIdentifier = [NSString stringWithFormat:@"possibleWordsTable_%lu", (unsigned long)i];
            [tables addObject:tableView];
        }
        _wordsTableViews = [tables copy];
        for (UITableView *tableView in _wordsTableViews) {
            tableView.dataSource = self;
            tableView.delegate = self;
            [self.wordsScrollView addSubview:tableView];
        }
        [self layoutWordsTableViews];
        self.wordsScrollView.pagingEnabled = YES;
        self.wordsScrollView.delegate = self;
        self.wordsScrollView.showsHorizontalScrollIndicator = NO;
        self.wordsScrollView.showsVerticalScrollIndicator = NO;
    }
    return _wordsTableViews;
}

- (void)newGame:(HMNewGameViewController *)game startedWithHangman:(HMObject *)hangman createdByComputer:(BOOL)computer {
    self.parCalculated = NO;
    [self dismissViewControllerAnimated:YES completion:^{
        self.computerThought = computer;
        self.keyboardView.displaysStats = (!computer && [HMSettings displayStats]);
        self.wordsScrollView.hidden = (computer || ![HMSettings displayStats]);
        if (computer || ![HMSettings displayStats]) {
            [self.wordsPageControl removeFromSuperview];
        } else if (!self.wordsPageControl.superview) {
            [self.view addSubview:self.wordsPageControl];
        }
        self.hangmanLabel.superview.hidden = computer;
        self.computerWordsTableView.hidden = !computer;
        if (computer) {
            self.title = nil;
            [self hideLoadingIndicator];
            __weak typeof(self) weakSelf = self;
            [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
                NSString *start = hangman.knownSolution;
                NSUInteger parValue = [HMObject parForPhrase:start];//this takes a while
                __strong typeof(weakSelf) strongSelf = weakSelf;
                if (!strongSelf) {
                    return;
                }
                if ([strongSelf.hangman.knownSolution isEqualToString:start]) {//a new game might have started in the meantime with a different par
                    strongSelf.par = (parValue == NSUIntegerMax) ? -1 : (int)parValue;
                    strongSelf.parCalculated = YES;
                    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                        [strongSelf updateParLabel];
                    }];
                }
            }];
        }

        self.letter = nil;
        self.hangman = hangman;
    }];
}

- (void)updateParLabel {
    if (self.parCalculated && self.par >= 0) {
        self.title = [NSString stringWithFormat:@"%d (par %d)", (int)self.hangman.guessedLetters.count, self.par];
    } else {
        self.title = [NSString stringWithFormat:@"%d", (int)self.hangman.guessedLetters.count];
    }
}

- (void)changeHangmanLabelSize {
    if (!self.hangmanLabel.text.length || !self.hangmanLabel.font) {
        return;
    }
    UIScrollView *scrollSuperview = (UIScrollView *)self.hangmanLabel.superview;
    CGFloat availableWidth = scrollSuperview.bounds.size.width > 0 ? scrollSuperview.bounds.size.width : self.view.bounds.size.width;
    if (availableWidth <= 0) {
        return;
    }

    UIFont *baseFont = self.baseHangmanFont ?: self.hangmanLabel.font;
    CGFloat baseWidth = [self.hangmanLabel.text sizeWithAttributes:@{NSFontAttributeName: baseFont}].width;
    CGFloat horizontalPadding = 16.0;
    CGFloat maxContentWidth = MAX(1.0, availableWidth - horizontalPadding);
    UIFont *chosenFont = baseFont;
    if (baseWidth > maxContentWidth && baseWidth > 0) {
        CGFloat scaledSize = floor(baseFont.pointSize * (maxContentWidth / baseWidth));
        scaledSize = MAX(16.0, MIN(baseFont.pointSize, scaledSize));
        chosenFont = [UIFont fontWithName:baseFont.fontName size:scaledSize] ?: [UIFont monospacedSystemFontOfSize:scaledSize weight:UIFontWeightBold];
    }

    if (![self.hangmanLabel.font isEqual:chosenFont]) {
        self.hangmanLabel.font = chosenFont;
        [self setAttributedStringForWord:self.hangman.hangman inLabel:self.hangmanLabel font:chosenFont];
    }

    CGFloat textWidth = [self.hangmanLabel.text sizeWithAttributes:@{NSFontAttributeName: chosenFont}].width;
    CGFloat labelWidth = MAX(availableWidth, ceil(textWidth) + horizontalPadding);
    self.hangmanLabel.frame = CGRectMake(0.0, self.hangmanLabel.frame.origin.y, labelWidth, self.hangmanLabel.frame.size.height);
    [scrollSuperview setContentSize:CGSizeMake(labelWidth, scrollSuperview.bounds.size.height)];
    CGFloat maxOffsetX = MAX(0.0, labelWidth - availableWidth);
    CGFloat clampedOffsetX = MIN(MAX(0.0, scrollSuperview.contentOffset.x), maxOffsetX);
    [scrollSuperview setContentOffset:CGPointMake(clampedOffsetX, 0.0) animated:NO];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.hangmanLabel.frame.size.width > self.view.frame.size.width) {
        [(UIScrollView *)self.hangmanLabel.superview flashScrollIndicators];
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.computerWordsTableView.backgroundColor = [UIColor systemBackgroundColor];
    self.baseHangmanFont = self.hangmanLabel.font;
    self.wordsPageControl.currentPageIndicatorTintColor = [UIColor labelColor];
    self.wordsPageControl.pageIndicatorTintColor = [UIColor secondaryLabelColor];
    self.hangmanLabel.accessibilityIdentifier = @"hangmanLabel";
    self.guessLabel.accessibilityIdentifier = @"guessLabel";
    self.computerWordsTableView.accessibilityIdentifier = @"computerWordsTableView";
    self.keyboardView.displaysStats = [HMSettings displayStats];

    [self.drawerView removeAllParts];
    self.hangman = [HMObject blankHangmanWithWords:[HMObject randomSpecialPhrase]];
    [self.hangmanLabel addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)]];
    self.guessLabel.text = nil;

    [self.indicator removeFromSuperview];
}

//label can be nil, default is for hangmanlabel. font can be nil, default is label's font
- (void)setAttributedStringForWord:(NSString *)word inLabel:(UILabel *)label font:(UIFont *)font {
    if (!label) {
        label = self.hangmanLabel;
    }
    if (!font) {
        font = label.font;
    }
    if (!word) {
        label.text = nil;
        return;
    }

    NSMutableAttributedString *attributedWord = [[NSMutableAttributedString alloc] initWithString:word attributes:@{
        NSFontAttributeName: font,
        NSForegroundColorAttributeName: [UIColor labelColor]
    }];
    for (NSRange range = NSMakeRange(0, 1); range.location < word.length; range.location++) {
        NSString *character = [word substringWithRange:range];
        if ([character isEqualToString:PLACEHOLDER]) {
            [attributedWord addAttribute:NSForegroundColorAttributeName value:[UIColor systemRedColor] range:range];
        } else if (self.letter && [character isEqualToString:self.letter]) {
            [attributedWord addAttribute:NSForegroundColorAttributeName value:[UIColor systemBlueColor] range:range];
        }
    }
    label.attributedText = [attributedWord copy];
}

- (void)setHangman:(HMObject *)hangman {
    HMObject *oldHangman = _hangman;
    _hangman = hangman;
    [self setAttributedStringForWord:hangman.hangman inLabel:self.hangmanLabel font:self.hangmanLabel.font];

    [self.drawerView setPartCount:(int)hangman.lettersGuessedWrong.count];

    if (!self.computerThought) {
        self.title = nil;

        if ([HMSettings displayStats]) {
            [self showLoadingIndicator];
            NSUInteger generation = ++self.loadGeneration;
            __weak typeof(self) weakSelf = self;
            [hangman loadWithCompletion:^{
                __strong typeof(weakSelf) strongSelf = weakSelf;
                if (!strongSelf || strongSelf.loadGeneration != generation || strongSelf.hangman != hangman) {
                    return;
                }
                if (![oldHangman sameWordLengthsAsHangman:hangman]) {
                    [strongSelf.wordsTableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
                    strongSelf.wordsTableViews = nil;
                }
                for (UITableView *tableView in strongSelf.wordsTableViews) {
                    [tableView reloadData];
                    [tableView flashScrollIndicators];
                }
                [strongSelf.wordsScrollView flashScrollIndicators];
                [strongSelf hideLoadingIndicator];
                [strongSelf.keyboardView reloadData];

                strongSelf.title = [NSString stringWithFormat:@"%g", [hangman allPhraseCount]];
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
}

#pragma mark - UITableViewDataSource & UITableViewDelegate

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (self.computerWordsTableView == tableView) {
        return nil;
    }
    if (!self.hangman.hasLoaded) {
        return @"Possible words";
    }
    NSUInteger tableIndex = [self.wordsTableViews indexOfObject:tableView];
    if (tableIndex == NSNotFound || tableIndex >= self.hangman.possibles.count) {
        return @"Possible words";
    }
    int count = (int)[self.hangman.possibles[tableIndex] count];
    NSUInteger wordLength = (tableIndex < self.hangman.words.count) ? [self.hangman.words[tableIndex] length] : 0;
    if (self.wordsTableViews.count > 1) {
        NSString *letterUnit = (wordLength == 1) ? @"letter" : @"letters";
        return [NSString stringWithFormat:@"Word %lu of %lu (%lu %@) — %d possible",
                (unsigned long)(tableIndex + 1),
                (unsigned long)self.wordsTableViews.count,
                (unsigned long)wordLength,
                letterUnit,
                count];
    }
    if (count == 0) {
        return @"No possible words";
    }
    return count == 1 ? @"Possible word (1)" : [NSString stringWithFormat:@"Possible words (%d)", count];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.computerWordsTableView) {
        return (NSInteger)self.hangman.words.count;
    }
    if (!self.hangman.hasLoaded) {
        return 0;
    }
    NSUInteger tableIndex = [self.wordsTableViews indexOfObject:tableView];
    if (tableIndex == NSNotFound || tableIndex >= self.hangman.possibles.count) {
        return 0;
    }
    return [self.hangman.possibles[tableIndex] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *const cellIdentifier = @"HMWordCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    if (tableView == self.computerWordsTableView) {
        if ((NSUInteger)indexPath.row < self.hangman.words.count) {
            NSString *word = self.hangman.words[indexPath.row];
            UIFont *font = [self.hangmanLabel.font fontWithSize:cell.textLabel.font.pointSize];
            [self setAttributedStringForWord:word inLabel:cell.textLabel font:font];
            cell.textLabel.textAlignment = NSTextAlignmentCenter;
        }
    } else if (self.hangman.hasLoaded) {
        NSUInteger tableIndex = [self.wordsTableViews indexOfObject:tableView];
        if (tableIndex != NSNotFound && tableIndex < self.hangman.possibles.count) {
            NSArray *possibles = self.hangman.possibles[tableIndex];
            if ((NSUInteger)indexPath.row < possibles.count) {
                [self setAttributedStringForWord:possibles[indexPath.row] inLabel:cell.textLabel font:[self.hangmanLabel.font fontWithSize:cell.textLabel.font.pointSize]];
                cell.textLabel.textAlignment = NSTextAlignmentLeft;
            }
        }
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *word = nil;
    if (tableView == self.computerWordsTableView) {
        if ((NSUInteger)indexPath.row < self.hangman.words.count) {
            word = self.hangman.words[indexPath.row];
            if ([word rangeOfString:PLACEHOLDER].length == 1) {
                word = nil;
            }
        }
    } else {
        NSUInteger tableIndex = [self.wordsTableViews indexOfObject:tableView];
        if (tableIndex != NSNotFound && tableIndex < self.hangman.possibles.count) {
            NSArray *possibles = self.hangman.possibles[tableIndex];
            if ((NSUInteger)indexPath.row < possibles.count) {
                word = possibles[indexPath.row];
            }
        }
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

- (UIContextMenuConfiguration *)tableView:(UITableView *)tableView contextMenuConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point {
    NSString *word = nil;
    if (tableView == self.computerWordsTableView) {
        if ((NSUInteger)indexPath.row < self.hangman.words.count) {
            NSString *candidate = self.hangman.words[indexPath.row];
            if ([candidate rangeOfString:PLACEHOLDER].length != 1) {
                word = candidate;
            }
        }
    } else {
        NSUInteger tableIndex = [self.wordsTableViews indexOfObject:tableView];
        if (tableIndex != NSNotFound && tableIndex < self.hangman.possibles.count) {
            NSArray *possibles = self.hangman.possibles[tableIndex];
            if ((NSUInteger)indexPath.row < possibles.count) {
                word = possibles[indexPath.row];
            }
        }
    }
    if (!word) {
        return nil;
    }
    return [UIContextMenuConfiguration configurationWithIdentifier:nil previewProvider:nil actionProvider:^UIMenu *(NSArray<UIMenuElement *> *suggestedActions) {
        UIAction *copyAction = [UIAction actionWithTitle:@"Copy" image:[UIImage systemImageNamed:@"doc.on.doc"] identifier:nil handler:^(__kindof UIAction *action) {
            [UIPasteboard generalPasteboard].string = word;
        }];
        return [UIMenu menuWithTitle:@"" children:@[copyAction]];
    }];
}

- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.computerWordsTableView) {
        if ((NSUInteger)indexPath.row < self.hangman.words.count) {
            return [self.hangman.words[indexPath.row] rangeOfString:PLACEHOLDER].length != 1;
        }
        return NO;
    }
    return YES;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    segue.destinationViewController.modalPresentationStyle = UIModalPresentationFullScreen;
    id delegateResponder = nil;
    if ([segue.destinationViewController isKindOfClass:[UINavigationController class]]) {
        UIViewController *controller = [[(UINavigationController *)segue.destinationViewController viewControllers] lastObject];
        if ([controller respondsToSelector:@selector(setDelegate:)]) {
            delegateResponder = controller;
        }
    } else if ([segue.destinationViewController respondsToSelector:@selector(setDelegate:)]) {
        delegateResponder = segue.destinationViewController;
    }
    [(HMNewGameViewController *)delegateResponder setDelegate:self];
}

@end
