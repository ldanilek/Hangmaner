//
//  HangmanerTests.m
//  HangmanerTests
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HangmanerTests.h"
#import "HMObject.h"

@implementation HangmanerTests

- (void)testWordLettersGuessedWrong {
    int wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"super"];
    STAssertEquals(wrong, 4, @"four wrong guesses");
    wrong=[HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"back to the future"];
    STAssertEquals(wrong, 5, @"5");
    wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"zill"];
    STAssertEquals(wrong, 19, @"don't panic");
}

- (void)testPar {
    int par = [HMObject parForPhrase:@"nonmanagement glutinously sleddings intercut placarding accessible mentioned voyeuristically"];
    STAssertEquals(par, 18, @"minimum to guess all letters in this phrase is 18");
}

- (void)testLongestWord {
    NSString *longest;
    for (NSString *word in [HMObject allWords]) {
        if (word.length>longest.length) {
            longest=word;
        }
    }
    NSLog(@"longest word is %@, %d", longest, longest.length);
    NSLog(nil);
}

- (void)setUp
{
    [super setUp];
    
    // Set-up code here.
}

- (void)tearDown
{
    // Tear-down code here.
    
    [super tearDown];
}

@end
