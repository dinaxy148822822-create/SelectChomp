from pathlib import Path
import plistlib
p=Path(__file__).resolve().parents[1];s=(p/'Tweak.xm').read_text()
assert '@interface SB' not in s
assert 'SelectBlocks.state' not in s
assert 'secureTextEntry' in s and 'length>96' in s
assert 'majorVersion<12' in s and 'com.apple.springboard' in s and 'com.apple.Preferences' in s
assert 'UIApplicationWillResignActiveNotification' in s
assert 'preferredFramesPerSecond=30' in s and 'self.displayLink.paused=' in s
assert 'SCValid(&_game)' in s
assert 'SCChompFrameProxy' in s and '@property(nonatomic,weak) SCGameController' in s
assert 'initWithFrame:origin.screen.bounds' in s
assert '%hook UITextView' in s and '%hook WKWebView' in s
for variant,arch in [('rootless','iphoneos-arm64'),('rootful','iphoneos-arm'),('rootful-legacy','iphoneos-arm')]:
 text=(p/('packaging/'+variant+'.control')).read_text();assert 'Package: local.selectchomp' in text and 'Version: 0.1.0' in text and 'Architecture: '+arch in text
print('PASS: separate package/classes/storage, bounded selection, excluded system processes, 30 fps and pause lifecycle')
