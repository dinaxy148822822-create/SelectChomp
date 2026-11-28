#import <Foundation/Foundation.h>
#import <AudioToolbox/AudioToolbox.h>
#include <math.h>
// Original short synthesized cues, not samples or melodies from the arcade game.
@interface SCChompAudio:NSObject {SystemSoundID _ids[5];double _lastDot;}
@property(nonatomic,assign) BOOL enabled;
- (void)play:(int)cue;
@end
@implementation SCChompAudio
- (instancetype)init {if((self=[super init])){id value=[NSUserDefaults.standardUserDefaults objectForKey:@"SelectChomp.sound.v1"];_enabled=value?[value boolValue]:YES;
 NSString *cache=[NSSearchPathForDirectoriesInDomains(NSCachesDirectory,NSUserDomainMask,YES).firstObject stringByAppendingPathComponent:@"SelectChompAudio-v1"];
 if(!cache)return self;
 [NSFileManager.defaultManager createDirectoryAtPath:cache withIntermediateDirectories:YES attributes:nil error:nil];
 for(int cue=0;cue<5;cue++){
  int count=cue==0?1102:(cue==1?4410:(cue==2?5512:8820));uint32_t size=44+count*2;NSMutableData *wav=[NSMutableData dataWithLength:size];uint8_t *b=(uint8_t *)wav.mutableBytes;
  memcpy(b,"RIFF",4);uint32_t n=size-8;memcpy(b+4,&n,4);memcpy(b+8,"WAVEfmt ",8);n=16;memcpy(b+16,&n,4);uint16_t s=1;memcpy(b+20,&s,2);memcpy(b+22,&s,2);n=22050;memcpy(b+24,&n,4);n=44100;memcpy(b+28,&n,4);s=2;memcpy(b+32,&s,2);s=16;memcpy(b+34,&s,2);memcpy(b+36,"data",4);n=count*2;memcpy(b+40,&n,4);
  int16_t *pcm=(int16_t *)(b+44);double phase=0;
  for(int i=0;i<count;i++){double t=(double)i/count;double hz=cue==0?440+360*t:cue==1?350+600*t:cue==2?600+900*t:cue==3?600-480*t:420+180*(int)(t*4);phase+=2*M_PI*hz/22050;double envelope=fmin(1.,t*30)*fmin(1.,(1-t)*16);pcm[i]=(int16_t)(5000*sin(phase)*envelope);}
  NSString *path=[cache stringByAppendingPathComponent:[NSString stringWithFormat:@"cue-%d.wav",cue]];
  if([wav writeToFile:path options:NSDataWritingAtomic error:nil]&&AudioServicesCreateSystemSoundID((__bridge CFURLRef)[NSURL fileURLWithPath:path],&_ids[cue])==kAudioServicesNoError){UInt32 yes=1;AudioServicesSetProperty(kAudioServicesPropertyIsUISound,sizeof(SystemSoundID),&_ids[cue],sizeof(yes),&yes);}
 }
 }return self;}
- (void)play:(int)cue {if(!self.enabled||cue<0||cue>=5||!_ids[cue])return;double now=NSProcessInfo.processInfo.systemUptime;if(cue==0&&now-_lastDot<.075)return;if(cue==0)_lastDot=now;AudioServicesPlaySystemSound(_ids[cue]);}
- (void)dealloc {for(int i=0;i<5;i++)if(_ids[i])AudioServicesDisposeSystemSoundID(_ids[i]);}
@end
