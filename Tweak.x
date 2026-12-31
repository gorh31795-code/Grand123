#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include "fishhook.h"

static NSArray<NSString *> *(*orig_NSSearchPathForDirectoriesInDomains)(NSSearchPathDirectory directory, NSSearchPathDomainMask domainMask, BOOL expandTilde);

NSArray<NSString *> *hook_NSSearchPathForDirectoriesInDomains(NSSearchPathDirectory directory, NSSearchPathDomainMask domainMask, BOOL expandTilde) {
    if (directory == NSApplicationSupportDirectory) {
        directory = NSDocumentDirectory;
    }
    return orig_NSSearchPathForDirectoriesInDomains(directory, domainMask, expandTilde);
}

@implementation NSFileManager (RedirectAppSupport)

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class class = [self class];

        SEL origSel1 = @selector(URLsForDirectory:inDomains:);
        SEL swizSel1 = @selector(mod_URLsForDirectory:inDomains:);
        method_exchangeImplementations(class_getInstanceMethod(class, origSel1), class_getInstanceMethod(class, swizSel1));

        SEL origSel2 = @selector(URLForDirectory:inDomain:appropriateForURL:create:error:);
        SEL swizSel2 = @selector(mod_URLForDirectory:inDomain:appropriateForURL:create:error:);
        method_exchangeImplementations(class_getInstanceMethod(class, origSel2), class_getInstanceMethod(class, swizSel2));

        rebind_symbols((struct rebinding[1]){{"NSSearchPathForDirectoriesInDomains", (void *)hook_NSSearchPathForDirectoriesInDomains, (void **)&orig_NSSearchPathForDirectoriesInDomains}}, 1);
    });
}

- (NSArray<NSURL *> *)mod_URLsForDirectory:(NSSearchPathDirectory)directory inDomains:(NSSearchPathDomainMask)domainMask {
    if (directory == NSApplicationSupportDirectory) {
        directory = NSDocumentDirectory;
    }
    return [self mod_URLsForDirectory:directory inDomains:domainMask];
}

- (NSURL *)mod_URLForDirectory:(NSSearchPathDirectory)directory inDomain:(NSSearchPathDomainMask)domain appropriateForURL:(NSURL *)url create:(BOOL)shouldCreate error:(NSError **)error {
    if (directory == NSApplicationSupportDirectory) {
        directory = NSDocumentDirectory;
    }
    return [self mod_URLForDirectory:directory inDomain:domain appropriateForURL:url create:shouldCreate error:error];
}

@end
