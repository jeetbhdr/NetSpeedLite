#import <Cocoa/Cocoa.h>
#import <ifaddrs.h>
#import <net/if.h>
#import <net/if_dl.h>

typedef struct {
    uint64_t received;
    uint64_t sent;
} NetworkBytes;

static NetworkBytes ReadNetworkBytes(void) {
    NetworkBytes result = {0, 0};
    struct ifaddrs *first = NULL;
    if (getifaddrs(&first) != 0 || first == NULL) return result;

    for (struct ifaddrs *item = first; item != NULL; item = item->ifa_next) {
        if (item->ifa_addr == NULL || item->ifa_data == NULL) continue;
        if (item->ifa_addr->sa_family != AF_LINK) continue;
        if ((item->ifa_flags & IFF_UP) == 0 || (item->ifa_flags & IFF_LOOPBACK) != 0) continue;

        const struct if_data *data = item->ifa_data;
        result.received += data->ifi_ibytes;
        result.sent += data->ifi_obytes;
    }

    freeifaddrs(first);
    return result;
}

static NSString *RateText(double bytesPerSecond) {
    double value = MAX(0.0, bytesPerSecond);
    if (value >= 1e9) return [NSString stringWithFormat:@"%.1f GB/s", value / 1e9];
    if (value >= 1e6) return [NSString stringWithFormat:@"%.1f MB/s", value / 1e6];
    // macOS background chatter sits at a few KB/s and would change the text
    // (and force a costly status-item redraw) nearly every tick.
    if (value < 1e4) return @"<10 KB/s";
    return [NSString stringWithFormat:@"%.0f KB/s", value / 1e3];
}

@interface AppDelegate : NSObject <NSApplicationDelegate>
@property(nonatomic, strong) NSStatusItem *statusItem;
@property(nonatomic, strong) NSTimer *timer;
@property(nonatomic) NetworkBytes previous;
@property(nonatomic) NSTimeInterval previousTime;
@end

@implementation AppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    self.statusItem.button.font = [NSFont monospacedDigitSystemFontOfSize:11 weight:NSFontWeightRegular];
    self.statusItem.button.title = @"↓ —  ↑ —";
    self.statusItem.button.toolTip = @"Live network throughput";

    NSMenu *menu = [[NSMenu alloc] init];
    NSMenuItem *heading = [[NSMenuItem alloc] initWithTitle:@"NetSpeedLite" action:nil keyEquivalent:@""];
    heading.enabled = NO;
    [menu addItem:heading];
    [menu addItem:[NSMenuItem separatorItem]];
    NSMenuItem *quit = [[NSMenuItem alloc] initWithTitle:@"Quit" action:@selector(quit:) keyEquivalent:@"q"];
    quit.target = self;
    [menu addItem:quit];
    self.statusItem.menu = menu;

    // Stop sampling while the displays are off; nobody can see the menu bar.
    NSNotificationCenter *workspace = NSWorkspace.sharedWorkspace.notificationCenter;
    [workspace addObserver:self selector:@selector(stopTimer)
                      name:NSWorkspaceScreensDidSleepNotification object:nil];
    [workspace addObserver:self selector:@selector(startTimer)
                      name:NSWorkspaceScreensDidWakeNotification object:nil];

    [self startTimer];
}

- (void)startTimer {
    if (self.timer != nil) return;
    self.previousTime = 0;  // discard the stale baseline from before the pause
    [self updateRate:nil];
    self.timer = [NSTimer scheduledTimerWithTimeInterval:2.0
                                                 target:self
                                               selector:@selector(updateRate:)
                                               userInfo:nil
                                                repeats:YES];
    self.timer.tolerance = 0.5;
}

- (void)stopTimer {
    [self.timer invalidate];
    self.timer = nil;
}

- (void)updateRate:(NSTimer *)timer {
    @autoreleasepool {
        NetworkBytes current = ReadNetworkBytes();
        NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;

        if (self.previousTime > 0) {
            NSTimeInterval elapsed = MAX(0.001, now - self.previousTime);
            uint64_t receivedDelta = current.received >= self.previous.received
                ? current.received - self.previous.received : 0;
            uint64_t sentDelta = current.sent >= self.previous.sent
                ? current.sent - self.previous.sent : 0;
            NSString *title = [NSString stringWithFormat:@"↓ %@  ↑ %@",
                RateText((double)receivedDelta / elapsed),
                RateText((double)sentDelta / elapsed)];
            // Setting the title re-renders the status item (the main CPU cost),
            // so skip it when the text has not changed.
            if (![title isEqualToString:self.statusItem.button.title]) {
                self.statusItem.button.title = title;
            }
        }

        self.previous = current;
        self.previousTime = now;
    }
}

- (void)quit:(id)sender {
    [NSApp terminate:nil];
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSApplication *application = NSApplication.sharedApplication;
        AppDelegate *delegate = [[AppDelegate alloc] init];
        application.delegate = delegate;
        [application setActivationPolicy:NSApplicationActivationPolicyAccessory];
        [application run];
    }
    return 0;
}
