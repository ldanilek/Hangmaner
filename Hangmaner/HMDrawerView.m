//
//  HMDrawerView.m
//  Hangmaner
//
//  Created by Lee Danilek on 9/25/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMDrawerView.h"

@interface HMDrawerView ()

@property (nonatomic, strong) NSMutableArray *partPaths;
@property (nonatomic) CGFloat lastLayoutWidth;

@end

@implementation HMDrawerView

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.bounds.size.width != self.lastLayoutWidth) {
        int count = self.partCount;
        self.lastLayoutWidth = self.bounds.size.width;
        [self.partPaths removeAllObjects];
        for (int i = 0; i < count; i++) {
            [self addPart:(unsigned int)i];
        }
        [self setNeedsDisplay];
    }
}

- (void)setPartCount:(int)partCount {
    while (self.partCount>partCount) {
        [self removePart];
    }
    while (self.partCount<partCount) {
        [self addPart];
    }
    [self setNeedsDisplay];
}

- (void)addPart {
    [self addPart:(int)self.partPaths.count];
}

- (void)removePart {
    [self.partPaths removeLastObject];
}

- (void)removeAllParts {
    [self.partPaths removeAllObjects];
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.backgroundColor=[UIColor clearColor];
        self.userInteractionEnabled=NO;
    }
    return self;
}

#define HEAD_RADIUS 20
#define HEAD_Y 25
#define BODY_LENGTH 80
#define LEG_LENGTH 60
#define LEG_ANGLE M_PI/6
#define NECK_LENGTH 5
#define ARM_LENGTH 40
#define ARM_ANGLE M_PI/3
#define EYELINE_TO_NOSE 7
#define EYE_DIST 16
#define EYE_RADIUS 3
#define IRIS_RADIUS 1.5
#define PUPIL_RADIUS .3
#define GLASSES_RADIUS 4

#define MOUTH_CENTER_Y 50//10
#define MOUTH_TO_NOSE 10
#define MOUTH_ANGLE M_PI/6
#define NOSE_HEIGHT 5
#define NOSE_WIDTH 3
#define FOOT_LENGTH 15
#define FOOT_ANGLE .2

#define THUMB_LENGTH 8
#define FINGER_LENGTH 12
#define THUMB_ANGLE -.5
#define THUMB_TO_FINGER_ANGLE .6
#define FINGER_ANGLE .4

#define EAR_RADIUS 3
#define EAR_ANGLE 0

#define HAT_HEIGHT 7
#define HAT_WIDTH 50

#define NOSE_TO_MOUSTACHE 7
#define MOUSTACHE_LENTH 15
#define MOUSTACHE_CURL_RADIUS 2
#define BEARD_ANGLE -1 // from nose to edge of beard

#define IPAD_SCALE_INCREASE 1.7

- (void)addPart:(unsigned int)partIndex {
    CGFloat centerX = self.bounds.size.width/2;
    UIBezierPath *part = [UIBezierPath bezierPath];
    BOOL filled = NO;
    UIColor *color = [UIColor labelColor];
    BOOL iPad = ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad);
    double scale = 1+iPad*IPAD_SCALE_INCREASE;
    
    CGPoint bodyTop = CGPointMake(centerX, scale*(HEAD_Y+HEAD_RADIUS));
    CGPoint shoulders = CGPointMake(centerX, scale*(HEAD_Y+HEAD_RADIUS+NECK_LENGTH));
    CGPoint bodyBottom = CGPointMake(centerX, scale*(HEAD_Y+HEAD_RADIUS+BODY_LENGTH));
    CGPoint leftHeel = CGPointMake(bodyBottom.x+scale*LEG_LENGTH*sin(LEG_ANGLE), bodyBottom.y+scale*LEG_LENGTH*cos(LEG_ANGLE));
    CGPoint rightHeel = CGPointMake(bodyBottom.x-scale*LEG_LENGTH*sin(LEG_ANGLE), bodyBottom.y+scale*LEG_LENGTH*cos(LEG_ANGLE));
    CGPoint leftPalm = CGPointMake(shoulders.x+scale*ARM_LENGTH*sin(ARM_ANGLE), shoulders.y+scale*ARM_LENGTH*cos(ARM_ANGLE));
    CGPoint rightPalm = CGPointMake(shoulders.x-scale*ARM_LENGTH*sin(ARM_ANGLE), shoulders.y+scale*ARM_LENGTH*cos(ARM_ANGLE));
    CGPoint leftToes = CGPointMake(leftHeel.x+scale*FOOT_LENGTH*cos(FOOT_ANGLE), leftHeel.y+scale*FOOT_LENGTH*sin(FOOT_ANGLE));
    CGPoint rightToes = CGPointMake(rightHeel.x-scale*FOOT_LENGTH*cos(FOOT_ANGLE), rightHeel.y+scale*FOOT_LENGTH*sin(FOOT_ANGLE));
    
    switch (partIndex) {
        case 0:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX, scale*HEAD_Y) radius:scale*HEAD_RADIUS startAngle:0 endAngle:2*M_PI clockwise:NO];
            break;
            
        case 1:
            [part moveToPoint:bodyTop];
            [part addLineToPoint:bodyBottom];
            break;
            
        case 2:
            [part moveToPoint:shoulders];
            [part addLineToPoint:leftPalm];
            break;
            
        case 3:
            [part moveToPoint:shoulders];
            [part addLineToPoint:rightPalm];
            break;
            
        case 4:
            [part moveToPoint:bodyBottom];
            [part addLineToPoint:leftHeel];
            break;
            
        case 5:
            [part moveToPoint:bodyBottom];
            [part addLineToPoint:rightHeel];
            break;
            
        case 6:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX+scale*EYE_DIST/2, scale*(HEAD_Y-EYELINE_TO_NOSE)) radius:scale*EYE_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
            break;
            
        case 7:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX-scale*EYE_DIST/2, scale*(HEAD_Y-EYELINE_TO_NOSE)) radius:scale*EYE_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
            break;
            
        case 8:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX, scale*MOUTH_CENTER_Y) radius:scale*(HEAD_Y+MOUTH_TO_NOSE-MOUTH_CENTER_Y) startAngle:M_PI/2 - MOUTH_ANGLE endAngle:M_PI/2 + MOUTH_ANGLE clockwise:YES];
            break;
            
        case 9:
            [part moveToPoint:CGPointMake(centerX, scale*(HEAD_Y-NOSE_HEIGHT/2))];
            [part addLineToPoint:CGPointMake(centerX + scale*NOSE_WIDTH, scale*(HEAD_Y+NOSE_HEIGHT/2))];
            [part addLineToPoint:CGPointMake(centerX, scale*(HEAD_Y+NOSE_HEIGHT/2))];
            break;
            
        case 10:
            [part moveToPoint:leftHeel];
            [part addLineToPoint:leftToes];
            break;
            
        case 11:
            [part moveToPoint:rightHeel];
            [part addLineToPoint:rightToes];
            break;
            
        case 12:
            [part moveToPoint:leftPalm];
            [part addLineToPoint:CGPointMake(leftPalm.x+scale*FINGER_LENGTH*cos(THUMB_ANGLE+THUMB_TO_FINGER_ANGLE), leftPalm.y+scale*FINGER_LENGTH*sin(THUMB_ANGLE+THUMB_TO_FINGER_ANGLE))];
            break;
            
        case 13:
            [part moveToPoint:rightPalm];
            [part addLineToPoint:CGPointMake(rightPalm.x-scale*FINGER_LENGTH*cos(THUMB_ANGLE+THUMB_TO_FINGER_ANGLE), rightPalm.y+scale*FINGER_LENGTH*sin(THUMB_ANGLE+THUMB_TO_FINGER_ANGLE))];
            break;
            
        case 14:{
            [part moveToPoint:leftPalm];
            double angle = THUMB_ANGLE;
            [part addLineToPoint:CGPointMake(leftPalm.x+scale*THUMB_LENGTH*cos(angle), leftPalm.y+scale*THUMB_LENGTH*sin(angle))];
            angle+=THUMB_TO_FINGER_ANGLE+FINGER_ANGLE;
            for (int finger=0; finger<3; finger++) {
                [part moveToPoint:leftPalm];
                [part addLineToPoint:CGPointMake(leftPalm.x+scale*FINGER_LENGTH*cos(angle), leftPalm.y+scale*FINGER_LENGTH*sin(angle))];
                angle+=FINGER_ANGLE;
            }
            break;}
            
        case 15:{
            [part moveToPoint:rightPalm];
            double angle = THUMB_ANGLE;
            [part addLineToPoint:CGPointMake(rightPalm.x-scale*THUMB_LENGTH*cos(angle), rightPalm.y+scale*THUMB_LENGTH*sin(angle))];
            angle+=THUMB_TO_FINGER_ANGLE+FINGER_ANGLE;
            for (int finger=0; finger<3; finger++) {
                [part moveToPoint:rightPalm];
                [part addLineToPoint:CGPointMake(rightPalm.x-scale*FINGER_LENGTH*cos(angle), rightPalm.y+scale*FINGER_LENGTH*sin(angle))];
                angle+=FINGER_ANGLE;
            }
            break;}
            
        case 16:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX+scale*HEAD_RADIUS*cos(EAR_ANGLE), scale*(HEAD_Y+HEAD_RADIUS*sin(EAR_ANGLE))) radius:scale*EAR_RADIUS startAngle:-M_PI/2+EAR_ANGLE endAngle:M_PI/2+EAR_ANGLE clockwise:YES];
            break;
            
        case 17:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX-scale*HEAD_RADIUS*cos(EAR_ANGLE), scale*(HEAD_Y+HEAD_RADIUS*sin(EAR_ANGLE))) radius:scale*EAR_RADIUS startAngle:-EAR_ANGLE-M_PI/2 endAngle:-EAR_ANGLE+M_PI/2 clockwise:NO];
            break;
            
        case 18:
        {
            double hatAngle = acos((HEAD_RADIUS-HAT_HEIGHT)*1.0/HEAD_RADIUS);
            part=[UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX, HEAD_Y*scale) radius:HEAD_RADIUS*scale startAngle:3*M_PI_2 - hatAngle endAngle:-M_PI_2+hatAngle clockwise:YES];
            [part moveToPoint:CGPointMake(centerX-scale*sqrt(HEAD_RADIUS*HEAD_RADIUS - pow(HEAD_RADIUS-HAT_HEIGHT, 2)), scale*(HEAD_Y-HEAD_RADIUS+HAT_HEIGHT))];
            [part addLineToPoint:CGPointMake(centerX+scale*(-sqrt(HEAD_RADIUS*HEAD_RADIUS - pow(HEAD_RADIUS-HAT_HEIGHT, 2))+HAT_WIDTH), scale*(HEAD_Y-HEAD_RADIUS+HAT_HEIGHT))];
            filled=YES;
            color=[UIColor redColor];
            break;}
        
        case 19:
        {
            CGPoint leftMoustache = CGPointMake(centerX-scale*MOUSTACHE_LENTH/2, (HEAD_Y+NOSE_TO_MOUSTACHE)*scale);
            CGPoint rightMoustache = CGPointMake(centerX+scale*MOUSTACHE_LENTH/2, (HEAD_Y+NOSE_TO_MOUSTACHE)*scale);
            part=[UIBezierPath bezierPathWithArcCenter:CGPointMake(leftMoustache.x, leftMoustache.y-scale*MOUSTACHE_CURL_RADIUS) radius:scale*MOUSTACHE_CURL_RADIUS startAngle:-M_PI/2 endAngle:M_PI/2 clockwise:NO];
            [part addLineToPoint:rightMoustache];
            [part appendPath:[UIBezierPath bezierPathWithArcCenter:CGPointMake(rightMoustache.x, rightMoustache.y-scale*MOUSTACHE_CURL_RADIUS) radius:scale*MOUSTACHE_CURL_RADIUS startAngle:M_PI/2 endAngle:-M_PI/2 clockwise:NO]];
            color=[UIColor brownColor];
        }
            break;
        
        case 20:
        {
            CGPoint leftBeard = CGPointMake(centerX+scale*HEAD_RADIUS*cos(BEARD_ANGLE), scale*(HEAD_Y-HEAD_RADIUS*sin(BEARD_ANGLE)));
            CGPoint rightBeard = CGPointMake(centerX-scale*HEAD_RADIUS*cos(BEARD_ANGLE), scale*(HEAD_Y-HEAD_RADIUS*sin(BEARD_ANGLE)));
            double slope = tan(BEARD_ANGLE+M_PI_2);
            //find where x=centerX
            double intersect = leftBeard.y-slope*(centerX-leftBeard.x);
            [part moveToPoint:leftBeard];
            [part addLineToPoint:CGPointMake(centerX, intersect)];
            [part addLineToPoint:rightBeard];
            [part addLineToPoint:leftBeard];
            color=[UIColor brownColor];
            filled=YES;
        }
            break;
        
        case 21:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX+scale*EYE_DIST/2, scale*(HEAD_Y-EYELINE_TO_NOSE)) radius:scale*IRIS_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
        color=[UIColor blueColor];
        filled=YES;
        break;
        
        case 22:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX-scale*EYE_DIST/2, scale*(HEAD_Y-EYELINE_TO_NOSE)) radius:scale*IRIS_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
        color=[UIColor blueColor];
        filled=YES;
        break;
        
        case 23:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX+scale*EYE_DIST/2, scale*(HEAD_Y-EYELINE_TO_NOSE)) radius:scale*PUPIL_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
            filled=YES;
        break;
        
        case 24:
            part = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX-scale*EYE_DIST/2, scale*(HEAD_Y-EYELINE_TO_NOSE)) radius:scale*PUPIL_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
            filled=YES;
        break;
        
        case 25:
        {
            CGFloat eyeY = scale*(HEAD_Y-EYELINE_TO_NOSE);
            [part moveToPoint:CGPointMake(centerX-scale*sqrt(HEAD_RADIUS*HEAD_RADIUS-EYELINE_TO_NOSE*EYELINE_TO_NOSE), eyeY)];
            [part addArcWithCenter:CGPointMake(centerX-scale*EYE_DIST/2, eyeY) radius:GLASSES_RADIUS*scale startAngle:M_PI endAngle:4*M_PI clockwise:YES];
            [part addArcWithCenter:CGPointMake(centerX+scale*EYE_DIST/2, eyeY) radius:GLASSES_RADIUS*scale startAngle:-M_PI endAngle:2*M_PI clockwise:YES];
            [part addLineToPoint:CGPointMake(centerX+scale*sqrt(HEAD_RADIUS*HEAD_RADIUS-EYELINE_TO_NOSE*EYELINE_TO_NOSE), eyeY)];
            break;
        }
        
        default:
            break;
    }
    
    if (part) {
        [part setLineWidth:2];
        [part setLineCapStyle:kCGLineCapRound];
        [self.partPaths addObject:@[part, @(filled), color]];
    }
}

- (NSMutableArray *)partPaths {
    if (!_partPaths) {
        _partPaths=[NSMutableArray array];
    }
    return _partPaths;
}

- (int)partCount {
    return (int)self.partPaths.count;
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    for (NSArray *partArray in self.partPaths) {
        [(UIColor *)partArray[2] set];
        [partArray[0] stroke];
        if ([partArray[1] boolValue]) {
            [partArray[0] fill];
        }
    }
    // Drawing code
}


@end
