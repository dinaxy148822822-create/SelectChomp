#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import "MazeGame.h"
#import "TriggerWords.h"
#import "ChompAudio.h"
#include <math.h>
static UIWindow *gameWindow;
static __weak UIWindow *previousWindow;
static NSTimeInterval lastClose;
static UIColor *SCGhostColor(int i){static NSArray *colors;static dispatch_once_t once;dispatch_once(&once,^{colors=@[[UIColor colorWithRed:1 green:.31 blue:.36 alpha:1],[UIColor colorWithRed:1 green:.53 blue:.78 alpha:1],[UIColor colorWithRed:.23 green:.87 blue:.95 alpha:1],[UIColor colorWithRed:1 green:.65 blue:.25 alpha:1]];});return colors[MAX(0,MIN(3,i))];}
static void SCPlayer(CGContextRef c,CGPoint p,CGFloat r,int dir,double time,BOOL still){
 CGFloat angle=atan2(SCDY[MAX(0,MIN(3,dir))],SCDX[MAX(0,MIN(3,dir))]);CGFloat mouth=still?.16:.10+.35*fabs(sin(time*9));
 CGContextSetFillColorWithColor(c,[UIColor colorWithRed:1 green:.83 blue:.14 alpha:1].CGColor);CGContextMoveToPoint(c,p.x,p.y);CGContextAddArc(c,p.x,p.y,r,angle+mouth,angle+2*M_PI-mouth,0);CGContextClosePath(c);CGContextFillPath(c);
}
@interface SCChompCanvas:UIView
@property(nonatomic,assign) SCMazeGame *game;
@property(nonatomic,assign) double progress;
@property(nonatomic,assign) double time;
@end
@implementation SCChompCanvas
- (CGPoint)pointX:(int)x y:(int)y previousX:(int)px previousY:(int)py cell:(CGFloat)s origin:(CGPoint)o {
 double a=self.progress;double dx=x-px,dy=y-py;if(fabs(dx)>1){px=x;dx=0;}if(fabs(dy)>1){py=y;dy=0;}return CGPointMake(o.x+(px+dx*a+.5)*s,o.y+(py+dy*a+.5)*s);
}
- (void)drawRect:(CGRect)rect {
 SCMazeGame *g=self.game;if(!g)return;CGContextRef c=UIGraphicsGetCurrentContext();[[UIColor colorWithRed:.015 green:.025 blue:.065 alpha:1]setFill];UIRectFill(self.bounds);
 CGFloat s=MIN(self.bounds.size.width/SC_W,self.bounds.size.height/SC_H);CGPoint o=CGPointMake((self.bounds.size.width-SC_W*s)/2,(self.bounds.size.height-SC_H*s)/2);
 CGContextSetLineWidth(c,MAX(1,s*.09));CGContextSetStrokeColorWithColor(c,[UIColor colorWithRed:.18 green:.40 blue:1 alpha:1].CGColor);
 for(int y=0;y<SC_H;y++)for(int x=0;x<SC_W;x++){
  CGRect r=CGRectMake(o.x+x*s,o.y+y*s,s,s);
  if(!SCWalk(x,y)){
   [[UIColor colorWithRed:.025 green:.055 blue:.16 alpha:1]setFill];UIRectFill(r);
   for(int d=0;d<4;d++){int nx=x+SCDX[d],ny=y+SCDY[d];if(SCWalk(nx,ny)){
    if(d==0){CGContextMoveToPoint(c,r.origin.x,r.origin.y);CGContextAddLineToPoint(c,r.origin.x,CGRectGetMaxY(r));}
    if(d==2){CGContextMoveToPoint(c,CGRectGetMaxX(r),r.origin.y);CGContextAddLineToPoint(c,CGRectGetMaxX(r),CGRectGetMaxY(r));}
    if(d==1){CGContextMoveToPoint(c,r.origin.x,r.origin.y);CGContextAddLineToPoint(c,CGRectGetMaxX(r),r.origin.y);}
    if(d==3){CGContextMoveToPoint(c,r.origin.x,CGRectGetMaxY(r));CGContextAddLineToPoint(c,CGRectGetMaxX(r),CGRectGetMaxY(r));}
   }}CGContextStrokePath(c);
  }else if(g->dots[y][x]){
   CGFloat radius=s*(g->dots[y][x]==2?.27:.085);[[UIColor colorWithRed:1 green:.91 blue:.69 alpha:1]setFill];CGContextFillEllipseInRect(c,CGRectMake(CGRectGetMidX(r)-radius,CGRectGetMidY(r)-radius,radius*2,radius*2));
  }
 }
 for(int i=0;i<4;i++){
  SCGhost *v=&g->ghosts[i];CGPoint p=[self pointX:v->x y:v->y previousX:v->px previousY:v->py cell:s origin:o];CGFloat r=s*.41;BOOL scared=g->power>0&&v->wait==0;
  UIColor *color=scared?[UIColor colorWithRed:.20 green:.30 blue:1 alpha:1]:SCGhostColor(i);CGContextSetAlpha(c,v->wait>0?.45:1);[color setFill];
  UIBezierPath *body=[UIBezierPath bezierPath];[body moveToPoint:CGPointMake(p.x-r,p.y+r)];[body addLineToPoint:CGPointMake(p.x-r,p.y)];[body addArcWithCenter:p radius:r startAngle:M_PI endAngle:0 clockwise:YES];[body addLineToPoint:CGPointMake(p.x+r,p.y+r)];
  for(int j=3;j>=0;j--)[body addLineToPoint:CGPointMake(p.x-r+j*r*.5,p.y+r-(j%2)*r*.28)];[body closePath];[body fill];
  [[UIColor whiteColor]setFill];for(int eye=0;eye<2;eye++){CGFloat ex=p.x+(eye?1:-1)*r*.37;CGContextFillEllipseInRect(c,CGRectMake(ex-r*.24,p.y-r*.24,r*.48,r*.60));[[UIColor colorWithRed:.07 green:.10 blue:.32 alpha:1]setFill];CGContextFillEllipseInRect(c,CGRectMake(ex-r*.12+SCDX[v->dir]*r*.10,p.y-r*.05+SCDY[v->dir]*r*.10,r*.24,r*.30));[[UIColor whiteColor]setFill];}CGContextSetAlpha(c,1);
 }
 CGPoint player=[self pointX:g->x y:g->y previousX:g->px previousY:g->py cell:s origin:o];SCPlayer(c,player,s*.43,g->dir,self.time,UIAccessibilityIsReduceMotionEnabled());
}
@end
@interface SCChompButton:UIButton
@property(nonatomic,copy) NSString *caption;
@property(nonatomic,assign) NSInteger direction;
@property(nonatomic,copy) void(^activation)(void);
@end
@implementation SCChompButton
- (void)activate {if(self.activation)self.activation();}
- (void)setHighlighted:(BOOL)v{[super setHighlighted:v];[self setNeedsDisplay];}
- (void)drawRect:(CGRect)rect{
 CGRect r=CGRectInset(self.bounds,1,1);UIBezierPath *body=[UIBezierPath bezierPathWithRoundedRect:r cornerRadius:9];[[UIColor colorWithRed:self.highlighted?.15:.075 green:self.highlighted?.27:.13 blue:self.highlighted?.55:.28 alpha:1]setFill];[body fill];[[UIColor colorWithRed:.25 green:.43 blue:.80 alpha:1]setStroke];body.lineWidth=1.5;[body stroke];
 if(self.direction>=0){CGContextRef c=UIGraphicsGetCurrentContext();CGContextSaveGState(c);CGContextTranslateCTM(c,CGRectGetMidX(r),CGRectGetMidY(r)+(self.highlighted?1:0));CGContextRotateCTM(c,self.direction*M_PI/2);[[UIColor colorWithRed:1 green:.85 blue:.23 alpha:1]setFill];CGContextMoveToPoint(c,-11,0);CGContextAddLineToPoint(c,3,-11);CGContextAddLineToPoint(c,3,-5);CGContextAddLineToPoint(c,12,-5);CGContextAddLineToPoint(c,12,5);CGContextAddLineToPoint(c,3,5);CGContextAddLineToPoint(c,3,11);CGContextClosePath(c);CGContextFillPath(c);CGContextRestoreGState(c);}
 else{NSDictionary *attributes=@{NSFontAttributeName:[UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightBold],NSForegroundColorAttributeName:UIColor.whiteColor};CGSize s=[self.caption sizeWithAttributes:attributes];[self.caption drawAtPoint:CGPointMake((r.size.width-s.width)/2,(r.size.height-s.height)/2) withAttributes:attributes];}
}
@end
@class SCGameController;
@interface SCChompFrameProxy:NSObject
@property(nonatomic,weak) SCGameController *controller;
- (void)frame:(CADisplayLink *)link;
@end
@interface SCGameController:UIViewController {
 SCMazeGame _game;BOOL _paused,_closing,_appeared,_entryRunning;double _lastTick,_accumulator,_lastSave;int _best;
}
@property(nonatomic,strong) CADisplayLink *displayLink;
@property(nonatomic,strong) SCChompAudio *audio;
@property(nonatomic,strong) SCChompCanvas *canvas;
@property(nonatomic,strong) UIStackView *surface;
@property(nonatomic,strong) UILabel *logo;
@property(nonatomic,strong) UILabel *hud;
@property(nonatomic,strong) UILabel *status;
@property(nonatomic,strong) SCChompButton *pauseButton;
@property(nonatomic,strong) SCChompButton *soundButton;
@property(nonatomic,strong) UIImageView *flyingWord;
@property(nonatomic,copy) NSString *entryWord;
@property(nonatomic,strong) UIFont *entryFont;
@property(nonatomic,strong) UIImage *entryImage;
@property(nonatomic,assign) CGRect entryRect;
- (void)frame:(CADisplayLink *)link;
@end
@implementation SCChompFrameProxy
- (void)frame:(CADisplayLink *)link{[self.controller frame:link];}
@end
@implementation SCGameController
- (SCChompButton *)button:(NSString *)caption name:(NSString *)name direction:(NSInteger)direction action:(void(^)(void))action {
 SCChompButton *b=[SCChompButton buttonWithType:UIButtonTypeCustom];b.caption=caption;b.direction=direction;b.activation=action;b.exclusiveTouch=YES;b.accessibilityLabel=name;b.backgroundColor=UIColor.clearColor;[b addTarget:b action:@selector(activate) forControlEvents:UIControlEventTouchUpInside];return b;
}
- (UILabel *)label:(CGFloat)size {UILabel *v=[UILabel new];v.font=[UIFont monospacedDigitSystemFontOfSize:size weight:UIFontWeightSemibold];v.textColor=UIColor.whiteColor;v.textAlignment=NSTextAlignmentCenter;v.adjustsFontSizeToFitWidth=YES;v.minimumScaleFactor=.6;return v;}
- (void)viewDidLoad{
 [super viewDidLoad];self.view.backgroundColor=[UIColor colorWithRed:.025 green:.035 blue:.08 alpha:1];self.audio=[SCChompAudio new];_entryRunning=YES;
 NSUserDefaults *defaults=NSUserDefaults.standardUserDefaults;NSData *data=[defaults dataForKey:@"SelectChomp.state.v1"];BOOL valid=NO;
 if([data isKindOfClass:NSData.class]&&data.length==sizeof(_game)){[data getBytes:&_game length:sizeof(_game)];valid=SCValid(&_game);}
 if(!valid)SCNew(&_game,arc4random());_paused=valid&&!_game.over;_best=MAX(0,MIN(999999999,[defaults integerForKey:@"SelectChomp.best.v1"]));
 UIScrollView *scroll=[UIScrollView new];scroll.translatesAutoresizingMaskIntoConstraints=NO;scroll.delaysContentTouches=NO;scroll.showsVerticalScrollIndicator=NO;[self.view addSubview:scroll];
 UIStackView *root=[UIStackView new];self.surface=root;root.axis=UILayoutConstraintAxisVertical;root.spacing=6;root.translatesAutoresizingMaskIntoConstraints=NO;root.semanticContentAttribute=UISemanticContentAttributeForceLeftToRight;[scroll addSubview:root];UILayoutGuide *safe=self.view.safeAreaLayoutGuide;
 [NSLayoutConstraint activateConstraints:@[[scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],[scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],[scroll.topAnchor constraintEqualToAnchor:safe.topAnchor],[scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],[root.leadingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.leadingAnchor constant:16],[root.trailingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.trailingAnchor constant:-16],[root.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:8],[root.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-8],[root.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor constant:-32]]];
 NSLayoutConstraint *height=[root.heightAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.heightAnchor constant:-16];height.priority=750;height.active=YES;
 __weak typeof(self) weak=self;
 self.logo=[self label:30];self.logo.font=[UIFont systemFontOfSize:30 weight:UIFontWeightBlack];self.logo.text=self.entryWord.length?self.entryWord.uppercaseString:@"PAC-MAN";self.logo.textColor=[UIColor colorWithRed:1 green:.83 blue:.14 alpha:1];
 UIView *balance=[UIView new];[balance.widthAnchor constraintEqualToConstant:44].active=YES;
 self.soundButton=[self button:self.audio.enabled?@"SND":@"OFF" name:@"Переключить звук" direction:-1 action:^{SCGameController *s=weak;if(!s)return;s.audio.enabled=!s.audio.enabled;[NSUserDefaults.standardUserDefaults setBool:s.audio.enabled forKey:@"SelectChomp.sound.v1"];s.soundButton.caption=s.audio.enabled?@"SND":@"OFF";[s.soundButton setNeedsDisplay];if(s.audio.enabled)[s.audio play:1];}];[self.soundButton.widthAnchor constraintEqualToConstant:44].active=YES;
 UIStackView *title=[[UIStackView alloc]initWithArrangedSubviews:@[balance,self.logo,self.soundButton]];title.spacing=6;[title.heightAnchor constraintEqualToConstant:36].active=YES;[root addArrangedSubview:title];
 self.hud=[self label:13];[self.hud.heightAnchor constraintEqualToConstant:28].active=YES;[root addArrangedSubview:self.hud];
 self.pauseButton=[self button:@"PAUSE" name:@"Пауза или продолжить" direction:-1 action:^{SCGameController *s=weak;if(!s||s->_game.over)return;s->_paused=!s->_paused;s->_lastTick=0;[s persist];[s refresh];}];
 SCChompButton *reset=[self button:@"RESET" name:@"Новая игра" direction:-1 action:^{[weak restartGame];}];SCChompButton *exit=[self button:@"EXIT" name:@"Сохранить и выйти" direction:-1 action:^{[weak closeGame];}];
 UIStackView *toolbar=[[UIStackView alloc]initWithArrangedSubviews:@[self.pauseButton,reset,exit]];toolbar.distribution=UIStackViewDistributionFillEqually;toolbar.spacing=6;[toolbar.heightAnchor constraintEqualToConstant:40].active=YES;[root addArrangedSubview:toolbar];
 self.canvas=[SCChompCanvas new];self.canvas.game=&_game;self.canvas.backgroundColor=UIColor.blackColor;[self.canvas.heightAnchor constraintGreaterThanOrEqualToConstant:252].active=YES;
 NSLayoutConstraint *ratio=[self.canvas.heightAnchor constraintEqualToAnchor:self.canvas.widthAnchor multiplier:(double)SC_H/SC_W];ratio.priority=500;ratio.active=YES;[root addArrangedSubview:self.canvas];
 self.status=[self label:12];self.status.textColor=[UIColor colorWithRed:.67 green:.75 blue:.91 alpha:1];[self.status.heightAnchor constraintEqualToConstant:20].active=YES;[root addArrangedSubview:self.status];
 NSArray *names=@[@"Влево",@"Вверх",@"Вправо",@"Вниз"];NSMutableArray *arrows=[NSMutableArray new];
 for(int d=0;d<4;d++){int direction=d;[arrows addObject:[self button:@"" name:names[d] direction:d action:^{[weak move:direction];}]];
  UISwipeGestureRecognizer *swipe=[[UISwipeGestureRecognizer alloc]initWithTarget:self action:@selector(swipe:)];UISwipeGestureRecognizerDirection directions[4]={UISwipeGestureRecognizerDirectionLeft,UISwipeGestureRecognizerDirectionUp,UISwipeGestureRecognizerDirectionRight,UISwipeGestureRecognizerDirectionDown};swipe.direction=directions[d];[self.canvas addGestureRecognizer:swipe];[scroll.panGestureRecognizer requireGestureRecognizerToFail:swipe];
 }
 for(NSArray *views in @[@[[UIView new],arrows[1],[UIView new]],@[arrows[0],arrows[3],arrows[2]]]){UIStackView *row=[[UIStackView alloc]initWithArrangedSubviews:views];row.distribution=UIStackViewDistributionFillEqually;row.spacing=6;[row.heightAnchor constraintEqualToConstant:46].active=YES;[root addArrangedSubview:row];}
 [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(background:) name:UIApplicationWillResignActiveNotification object:nil];
 SCChompFrameProxy *proxy=[SCChompFrameProxy new];proxy.controller=self;self.displayLink=[CADisplayLink displayLinkWithTarget:proxy selector:@selector(frame:)];self.displayLink.preferredFramesPerSecond=30;[self.displayLink addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];[self refresh];
}
- (void)finishEntry{[self.flyingWord removeFromSuperview];self.flyingWord=nil;self.entryImage=nil;self.entryFont=nil;self.logo.alpha=1;self.surface.alpha=1;_entryRunning=NO;self.surface.userInteractionEnabled=!_closing;_lastTick=0;[self refresh];}
- (void)viewDidAppear:(BOOL)animated{
 [super viewDidAppear:animated];if(_appeared)return;_appeared=YES;[self.view layoutIfNeeded];self.surface.alpha=0;self.surface.userInteractionEnabled=NO;
 BOOL reduce=UIAccessibilityIsReduceMotionEnabled();BOOL fly=!reduce&&self.entryImage&&!CGRectIsNull(self.entryRect)&&!CGRectIsEmpty(self.entryRect);
 if(!fly){[UIView animateWithDuration:reduce?.15:.30 animations:^{self.surface.alpha=1;} completion:^(BOOL done){[self finishEntry];}];return;}
 self.logo.alpha=0;UIImageView *word=[[UIImageView alloc]initWithImage:self.entryImage];self.flyingWord=word;word.contentMode=UIViewContentModeScaleAspectFit;word.frame=self.entryRect;word.isAccessibilityElement=NO;[self.view addSubview:word];CGRect target=[self.logo convertRect:[self.logo textRectForBounds:self.logo.bounds limitedToNumberOfLines:1] toView:self.view];
 [UIView animateWithDuration:.30 animations:^{self.surface.alpha=1;}];[UIView animateWithDuration:.62 delay:0 usingSpringWithDamping:.91 initialSpringVelocity:.1 options:0 animations:^{word.frame=target;} completion:^(BOOL done){[self finishEntry];}];[UIView animateWithDuration:.20 delay:.42 options:0 animations:^{word.alpha=0;self.logo.alpha=1;} completion:nil];
}
- (void)move:(int)direction{if(_paused||_closing||_entryRunning||_game.over)return;if(direction>=0&&direction<4)_game.wanted=direction;}
- (void)swipe:(UISwipeGestureRecognizer *)recognizer{int d=recognizer.direction==UISwipeGestureRecognizerDirectionLeft?0:recognizer.direction==UISwipeGestureRecognizerDirectionUp?1:recognizer.direction==UISwipeGestureRecognizerDirectionRight?2:3;[self move:d];}
- (void)frame:(CADisplayLink *)link{
 double now=link.timestamp,dt=_lastTick?fmax(0,fmin(.1,now-_lastTick)):0;_lastTick=now;if(_paused||_closing||_entryRunning||_game.over)return;
 _accumulator+=dt;int events=0;double interval=SCInterval(&_game);
 while(_accumulator>=interval){_accumulator-=interval;int e=SCStep(&_game);events|=e;if(e&SC_HIT){_accumulator=0;break;}interval=SCInterval(&_game);}
 if(events&(SC_HIT|SC_OVER))[self.audio play:3];else if(events&SC_LEVEL)[self.audio play:4];else if(events&SC_EAT)[self.audio play:2];else if(events&SC_POWER)[self.audio play:1];else if(events&SC_DOT)[self.audio play:0];
 if(events&(SC_HIT|SC_LEVEL|SC_OVER)||now-_lastSave>=5){[self persist];_lastSave=now;}
 self.canvas.progress=fmax(0,fmin(1,_accumulator/SCInterval(&_game)));self.canvas.time=now;[self refresh];
}
- (void)refresh{
 self.hud.text=[NSString stringWithFormat:@"SCORE %06d   BEST %06d",_game.score,MAX(_best,_game.score)];
 self.status.text=_game.over?@"Игра окончена · RESET — заново":_paused?@"Пауза · PLAY — продолжить":_game.ready?@"ГОТОВЬСЯ!": [NSString stringWithFormat:@"Жизни %d · Уровень %d · Осталось %d",_game.lives,_game.level,_game.remaining];
 NSString *caption=_paused?@"PLAY":@"PAUSE";if(![self.pauseButton.caption isEqualToString:caption]){self.pauseButton.caption=caption;[self.pauseButton setNeedsDisplay];}
 self.displayLink.paused=!_entryRunning&&(_paused||_closing||_game.over);if(_paused||_game.over)self.canvas.progress=1;self.canvas.alpha=_paused?.6:1;[self.canvas setNeedsDisplay];
}
- (void)persist{_best=MAX(_best,_game.score);NSUserDefaults *d=NSUserDefaults.standardUserDefaults;[d setInteger:_best forKey:@"SelectChomp.best.v1"];[d setObject:[NSData dataWithBytes:&_game length:sizeof(_game)] forKey:@"SelectChomp.state.v1"];}
- (void)restartGame{if(_closing||_entryRunning)return;BOOL wasPaused=_paused;_paused=YES;[self refresh];__weak typeof(self) weak=self;
 UIAlertController *a=[UIAlertController alertControllerWithTitle:@"Новая игра?" message:@"Текущая партия будет сброшена, рекорд сохранится." preferredStyle:UIAlertControllerStyleAlert];
 [a addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action){SCGameController *s=weak;if(s){s->_paused=wasPaused;s->_lastTick=0;[s refresh];}}]];
 [a addAction:[UIAlertAction actionWithTitle:@"Начать" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action){SCGameController *s=weak;if(s){[s persist];SCNew(&s->_game,arc4random());s->_paused=NO;s->_accumulator=s->_lastTick=0;[s persist];[s refresh];}}]];[self presentViewController:a animated:YES completion:nil];
}
- (void)background:(NSNotification *)note{_paused=YES;[self finishEntry];[self persist];[self refresh];}
- (void)closeGame{
 if(_closing)return;_closing=YES;[self persist];[self.displayLink invalidate];self.displayLink=nil;[NSNotificationCenter.defaultCenter removeObserver:self];[self finishEntry];self.view.userInteractionEnabled=NO;UIWindow *closing=gameWindow;BOOL reduce=UIAccessibilityIsReduceMotionEnabled();
 [UIView animateWithDuration:reduce?.12:.20 animations:^{self.surface.alpha=0;if(!reduce)self.surface.transform=CGAffineTransformMakeTranslation(0,24);} completion:^(BOOL finished){closing.hidden=YES;closing.rootViewController=nil;if(gameWindow==closing)gameWindow=nil;[previousWindow makeKeyWindow];lastClose=NSDate.timeIntervalSinceReferenceDate;}];
}
- (UIStatusBarStyle)preferredStatusBarStyle{return UIStatusBarStyleLightContent;}
- (void)dealloc{_canvas.game=NULL;[_displayLink invalidate];[NSNotificationCenter.defaultCenter removeObserver:self];}
@end

static BOOL UsableRect(CGRect rect) {
 return !CGRectIsNull(rect)&&!CGRectIsEmpty(rect)&&!CGRectIsInfinite(rect)&&isfinite(rect.origin.x)&&isfinite(rect.origin.y)&&isfinite(rect.size.width)&&isfinite(rect.size.height);
}
static void ShowGame(UIView *source,NSString *selected,CGRect selectedRect,CGFloat webFontSize) {
 if(!NSThread.isMainThread||gameWindow||!TriggerWord(selected)||NSDate.timeIntervalSinceReferenceDate-lastClose<2)return;
 if(UIApplication.sharedApplication.applicationState!=UIApplicationStateActive)return;
 UIWindow *origin=source.window;if(!origin)return;
 UIWindow *overlay=nil;
 if(@available(iOS 13.0,*)){
  UIWindowScene *scene=origin.windowScene;
  if(scene){if(scene.activationState!=UISceneActivationStateForegroundActive)return;overlay=[[UIWindow alloc]initWithWindowScene:scene];overlay.frame=scene.coordinateSpace.bounds;}
 }
 // Legacy iOS 12 and modern apps without scenes both use their own window.
 if(!overlay)overlay=[[UIWindow alloc]initWithFrame:origin.screen.bounds];
 // Render only the recognized word locally. Never capture the surrounding app.
 NSString *word=[selected stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
 UIFont *font=[UIFont systemFontOfSize:webFontSize>0?MIN(80,MAX(8,webFontSize)):17];UIColor *color=UIColor.blackColor;if(@available(iOS 13.0,*))color=UIColor.labelColor;
 if([source isKindOfClass:UITextView.class]){font=((UITextView *)source).font?:font;color=((UITextView *)source).textColor?:color;}
 else if([source isKindOfClass:UITextField.class]){font=((UITextField *)source).font?:font;color=((UITextField *)source).textColor?:color;}
 CGRect visible=UsableRect(selectedRect)?CGRectIntersection(selectedRect,source.bounds):CGRectNull;
 CGRect originRect=UsableRect(visible)?[source convertRect:visible toView:origin]:CGRectNull;
 UIImage *wordImage=nil;
 if(UsableRect(originRect)&&originRect.size.width<1500&&originRect.size.height<500){
  UIGraphicsImageRenderer *renderer=[[UIGraphicsImageRenderer alloc]initWithSize:originRect.size];
  wordImage=[renderer imageWithActions:^(UIGraphicsImageRendererContext *context){
   NSMutableParagraphStyle *style=[NSMutableParagraphStyle new];style.alignment=NSTextAlignmentNatural;style.lineBreakMode=NSLineBreakByClipping;
   [word drawInRect:CGRectMake(0,0,originRect.size.width,originRect.size.height) withAttributes:@{NSFontAttributeName:font,NSForegroundColorAttributeName:color,NSParagraphStyleAttributeName:style}];
  }];
 }
 previousWindow=origin;
 gameWindow=overlay;gameWindow.windowLevel=UIWindowLevelNormal+5;if(@available(iOS 13.0,*))gameWindow.overrideUserInterfaceStyle=UIUserInterfaceStyleDark;
 SCGameController *controller=[SCGameController new];controller.entryWord=word;controller.entryFont=font;controller.entryImage=wordImage;controller.entryRect=UsableRect(originRect)?[gameWindow convertRect:originRect fromWindow:origin]:CGRectNull;
 [origin endEditing:YES];gameWindow.rootViewController=controller;[gameWindow makeKeyAndVisible];
}
static char checkKey;
static void CheckSelection(UIView<UITextInput> *view) {
 if(!NSThread.isMainThread||gameWindow)return;
 if([view isKindOfClass:UITextField.class]&&((UITextField *)view).secureTextEntry)return;
 if([view isKindOfClass:UITextView.class]&&((UITextView *)view).secureTextEntry)return;
 NSUInteger generation=[objc_getAssociatedObject(view,&checkKey) unsignedIntegerValue]+1;objc_setAssociatedObject(view,&checkKey,@(generation),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
 __weak UIView<UITextInput> *weak=view;
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,450*NSEC_PER_MSEC),dispatch_get_main_queue(),^{
  UIView<UITextInput> *v=weak;if(!v||!v.window||[objc_getAssociatedObject(v,&checkKey) unsignedIntegerValue]!=generation)return;
  UITextRange *range=v.selectedTextRange;if(!range||range.empty)return;
  NSInteger length=[v offsetFromPosition:range.start toPosition:range.end];if(length<=0||length>96)return;
  NSString *selected=[v textInRange:range];if(!TriggerWord(selected))return;
  CGRect rect=[v firstRectForRange:range];ShowGame(v,selected,rect,0);
 });
}
@interface SCWebObserver : NSObject<UIGestureRecognizerDelegate>
+ (instancetype)shared;
- (void)selectionGesture:(UILongPressGestureRecognizer *)recognizer;
@end
@implementation SCWebObserver
+ (instancetype)shared {static SCWebObserver *o;static dispatch_once_t once;dispatch_once(&once,^{o=[self new];});return o;}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b{return YES;}
- (void)selectionGesture:(UILongPressGestureRecognizer *)r {
 if(r.state!=UIGestureRecognizerStateEnded||gameWindow)return;
 __weak WKWebView *weak=(WKWebView *)r.view;
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,650*NSEC_PER_MSEC),dispatch_get_main_queue(),^{WKWebView *v=weak;if(!v.window||gameWindow)return;
  NSArray *aliases=[SCTriggerAliases().allObjects sortedArrayUsingSelector:@selector(compare:)];
  NSData *data=[NSJSONSerialization dataWithJSONObject:aliases options:0 error:nil];NSString *json=[[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
  // Only a recognized name and its local geometry are returned, never arbitrary selected text.
  NSString *script=[NSString stringWithFormat:SCSelectionScriptTemplate,json];
  [v evaluateJavaScript:script completionHandler:^(id result,NSError *error){
   WKWebView *web=weak;if(error||!web.window||![result isKindOfClass:NSDictionary.class])return;
   NSDictionary *d=result;NSString *text=d[@"text"];if(!TriggerWord(text))return;
   CGRect rect=CGRectNull;CGFloat fontSize=17;
   NSArray *geometry=d[@"geometry"];
   if([geometry isKindOfClass:NSArray.class]&&geometry.count==8){
    BOOL numeric=YES;for(id n in geometry)if(![n isKindOfClass:NSNumber.class])numeric=NO;
    if(numeric){CGFloat viewportWidth=[geometry[6] doubleValue];CGFloat scale=viewportWidth>0?web.bounds.size.width/viewportWidth:0;
     if(isfinite(scale)&&scale>0){rect=CGRectMake(web.bounds.origin.x+([geometry[0] doubleValue]-[geometry[4] doubleValue])*scale,web.bounds.origin.y+([geometry[1] doubleValue]-[geometry[5] doubleValue])*scale,[geometry[2] doubleValue]*scale,[geometry[3] doubleValue]*scale);fontSize=[geometry[7] doubleValue]*scale;}
    }
   }
   ShowGame(web,text,rect,fontSize);
  }];
 });
}
@end
%group SelectionHooks
%hook UITextView
- (void)setSelectedTextRange:(UITextRange *)range {%orig;CheckSelection(self);}
- (void)setSelectedRange:(NSRange)range {%orig;CheckSelection(self);}
%end
%hook UITextField
- (void)setSelectedTextRange:(UITextRange *)range {%orig;CheckSelection(self);}
%end
%hook WKWebView
- (void)didMoveToWindow {%orig;static char installed;if(!self.window||objc_getAssociatedObject(self,&installed))return;
 UILongPressGestureRecognizer *r=[[UILongPressGestureRecognizer alloc]initWithTarget:[SCWebObserver shared] action:@selector(selectionGesture:)];r.minimumPressDuration=.5;r.cancelsTouchesInView=NO;r.delaysTouchesBegan=NO;r.delaysTouchesEnded=NO;r.delegate=[SCWebObserver shared];[self addGestureRecognizer:r];objc_setAssociatedObject(self,&installed,@YES,OBJC_ASSOCIATION_RETAIN_NONATOMIC);}
%end
%end
%ctor {@autoreleasepool {
 NSString *bundle=NSCundle.mainBundle.bundleIdentifier;NSString *path=NSCundle.mainBundle.bundlePath;
 if(![path hasSuffix:@".app"]||[bundle isEqualToString:@"com.apple.springboard"]||[bundle isEqualToString:@"com.apple.Preferences"])return;
 if(NSProcessInfo.processInfo.operatingSystemVersion.majorVersion<12)return;
 %init(SelectionHooks);
}}

