#import <Foundation/Foundation.h>
#import <substrate.h>

static NSArray<NSURL *> *(*orig_URLsForDirectory)(id self, SEL _cmd, NSSearchPathDirectory directory, NSSearchPathDomainMask domainMask);
static NSArray<NSURL *> *hook_URLsForDirectory(id self, SEL _cmd, NSSearchPathDirectory directory, NSSearchPathDomainMask domainMask) {
    if (directory == NSApplicationSupportDirectory) {
        directory = NSDocumentDirectory;
    }
    return orig_URLsForDirectory(self, _cmd, directory, domainMask);
}

static NSURL *(*orig_URLForDirectory)(id self, SEL _cmd, NSSearchPathDirectory directory, NSSearchPathDomainMask domain, NSURL *url, BOOL shouldCreate, NSError **error);
static NSURL *hook_URLForDirectory(id self, SEL _cmd, NSSearchPathDirectory directory, NSSearchPathDomainMask domain, NSURL *url, BOOL shouldCreate, NSError **error) {
    if (directory == NSApplicationSupportDirectory) {
        directory = NSDocumentDirectory;
    }
    return orig_URLForDirectory(self, _cmd, directory, domain, url, shouldCreate, error);
}

static NSArray<NSString *> *(*orig_NSSearchPathForDirectoriesInDomains)(NSSearchPathDirectory directory, NSSearchPathDomainMask domainMask, BOOL expandTilde);
static NSArray<NSString *> *hook_NSSearchPathForDirectoriesInDomains(NSSearchPathDirectory directory, NSSearchPathDomainMask domainMask, BOOL expandTilde) {
    if (directory == NSApplicationSupportDirectory) {
        directory = NSDocumentDirectory;
    }
    return orig_NSSearchPathForDirectoriesInDomains(directory, domainMask, expandTilde);
}

%ctor {
    Class fmClass = [NSFileManager class];
    MSHookMessageEx(fmClass, @selector(URLsForDirectory:inDomains:), (IMP)hook_URLsForDirectory, (IMP *)&orig_URLsForDirectory);
    MSHookMessageEx(fmClass, @selector(URLForDirectory:inDomain:appropriateForURL:create:error:), (IMP)hook_URLForDirectory, (IMP *)&orig_URLForDirectory);
    MSHookFunction((void *)NSSearchPathForDirectoriesInDomains, (void *)hook_NSSearchPathForDirectoriesInDomains, (void **)&orig_NSSearchPathForDirectoriesInDomains);
}
