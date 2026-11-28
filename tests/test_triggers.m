#import <Foundation/Foundation.h>
#import "../TriggerWords.h"
#include <assert.h>
int main(){@autoreleasepool{
 for(NSString *word in @[@"pacman",@"PACMAN",@"Pac-Man",@" пакман ",@"пак-ман",@"パックマン",@"팩맨",@"吃豆人",@"باك مان"])assert(TriggerWord(word));
 for(NSString *word in @[@"tetris",@"тетрис",@"pacman123",@"I like pacman",@"",@"password"])assert(!TriggerWord(word));
 assert(!TriggerWord(nil));puts("PASS: native aliases, exact matches and coexistence with Tetris");}return 0;}
