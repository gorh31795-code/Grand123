#import <Foundation/Foundation.h>
#import <objc/runtime.h>

@implementation NSFileManager (RedirectAppSupport)

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class class = [self class];

        SEL origSel1 = @selector(URLsForDirectory:inDomains:);
        SEL swizSel1 = @selector(mod_URLsForDirectory:inDomains:);
        Method origMethod1 = class_getInstanceMethod(class, origSel1);
        Method swizMethod1 = class_getInstanceMethod(class, swizSel1);
        method_exchangeImplementations(origMethod1, swizMethod1);

        SEL origSel2 = @selector(URLForDirectory:inDomain:appropriateForURL:create:error:);
        SEL swizSel2 = @selector(mod_URLForDirectory:inDomain:appropriateForURL:create:error:);
        Method origMethod2 = class_getInstanceMethod(class, origSel2);
        Method swizMethod2 = class_getInstanceMethod(class, swizSel2);
        method_exchangeImplementations(origMethod2, swizMethod2);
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
