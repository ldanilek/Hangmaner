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
    NSUInteger wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"super"];
    XCTAssertEqual(wrong, 4, @"four wrong guesses");
    wrong=[HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"back to the future"];
    XCTAssertEqual(wrong, 5, @"5");
    wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"zill"];
    XCTAssertEqual(wrong, 19, @"don't panic");
}

- (void)testPar {
    NSUInteger par = [HMObject parForPhrase:@"nonmanagement glutinously sleddings intercut placarding accessible mentioned voyeuristically"];
    XCTAssertEqual(par, 18, @"minimum to guess all letters in this phrase is 18");
}

- (void)testLongestWord {
    NSString *longest;
    for (NSString *word in [HMObject allWords]) {
        if (word.length>longest.length) {
            longest=word;
        }
    }
    NSLog(@"longest word is %@, %d", longest, (int)longest.length);
    NSLog(nil);
}
/*
- (void)testEulerNonBouncy {
    BOOL(^isIncreasing)(int) = ^(int num) {
        int prevDigit = 9;
        while (num) {
            int lastDigit=num%10;
            if (lastDigit>prevDigit) {
                return NO;
            }
            num/=10;
            prevDigit=lastDigit;
        }
        return YES;
    };
    BOOL(^isDecreasing)(int) = ^(int num) {
        int prevDigit = 0;
        while (num) {
            int lastDigit=num%10;
            if (lastDigit<prevDigit) {
                return NO;
            }
            num/=10;
            prevDigit=lastDigit;
        }
        return YES;
    };
    BOOL(^notBouncy)(int ) = ^(int num) {
        int prevDigit = -1;
        BOOL increasing=YES;
        BOOL decreasing=YES;
        while (num) {
            int lastDigit=num%10;
            if (prevDigit!=-1) {
                if (lastDigit>prevDigit) {
                    if (!decreasing) {
                        return NO;
                    }
                    increasing=NO;
                }
                if (lastDigit<prevDigit) {
                    if (!increasing) {
                        return NO;
                    }
                    decreasing=NO;
                }
            }
            num/=10;
            
            prevDigit=lastDigit;
        }
        return YES;
    };
    int numCount = 0;
    int num = 1;
    int maxNum=1e10;
    while (num<maxNum) {
        if (notBouncy(num)) {
            numCount++;
        }
        num++;
    }
    NSLog(@"%d", numCount);
    NSLog(Nil);
}*/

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
