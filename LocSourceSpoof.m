#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import <objc/runtime.h>
#import <dlfcn.h>

static BOOL hooked_returnNO(id self, SEL _cmd) {
    return NO;
}

static void patchSelectorToReturnNO(Class cls, SEL selector) {
    Method method = class_getInstanceMethod(cls, selector);
    if (!method) {
        return;
    }
    method_setImplementation(method, (IMP)hooked_returnNO);
}

__attribute__((constructor))
static void loc_source_spoof_init(void) {
    // 确保 CoreLocation 在查找类之前已加载进进程
    dlopen("/System/Library/Frameworks/CoreLocation.framework/CoreLocation", RTLD_NOW);

    Class sourceInfoClass = NSClassFromString(@"CLLocationSourceInformation");
    if (!sourceInfoClass) {
        return; // iOS 14 及以下不存在该类，安全退出
    }

    patchSelectorToReturnNO(sourceInfoClass, @selector(isSimulatedBySoftware));
    patchSelectorToReturnNO(sourceInfoClass, @selector(isProducedByAccessory));
}
