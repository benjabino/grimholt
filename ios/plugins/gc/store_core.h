// The one thing Grimholt may ever sell: the full game, once, for good. Notes go through GH_SK_CMD and GH_SK_OUT.
// It only wakes if the app was built with a product name (GHStore in Info.plist).
#import <StoreKit/StoreKit.h>

@interface GrimStore : NSObject <SKProductsRequestDelegate, SKPaymentTransactionObserver>
@property(nonatomic, copy) NSString *name;
@property(nonatomic, strong) SKProduct *product;
@property(nonatomic, strong) SKProductsRequest *asking;
@property(nonatomic, strong) NSTimer *timer;
@property(nonatomic) NSInteger last;
@property(nonatomic) NSInteger waiting;
@end

@implementation GrimStore

- (instancetype)init {
	self = [super init];
	NSString *n = [NSBundle.mainBundle objectForInfoDictionaryKey:@"GHStore"];
	if ([n isKindOfClass:NSString.class] && n.length) {
		self.name = n;
		[SKPaymentQueue.defaultQueue addTransactionObserver:self];
		[self fetch];
		setenv("GH_SK_HERE", "1", 1);
		[self tell];
	}
	return self;
}

- (void)fetch {
	if (self.product || self.asking) return;
	self.asking = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithObject:self.name]];
	self.asking.delegate = self;
	[self.asking start];
}

- (BOOL)owned {
	return [NSUserDefaults.standardUserDefaults boolForKey:@"gh_full"];
}

- (NSString *)price {
	if (self.product == nil) return @"";
	NSNumberFormatter *f = [NSNumberFormatter new];
	f.numberStyle = NSNumberFormatterCurrencyStyle;
	f.locale = self.product.priceLocale;
	return [f stringFromNumber:self.product.price] ?: @"";
}

- (void)tell {
	setenv("GH_SK_OWN", self.owned ? "1" : "0", 1);
	setenv("GH_SK_PRICE", self.price.UTF8String, 1);
}

- (void)answer:(NSString *)word {
	[self tell];
	if (self.waiting == 0) return;
	NSData *j = [NSJSONSerialization dataWithJSONObject:@{@"n" : @(self.waiting), @"say" : word} options:0 error:nil];
	setenv("GH_SK_OUT", [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding].UTF8String, 1);
	self.waiting = 0;
}

- (void)look {
	const char *raw = getenv("GH_SK_CMD");
	if (raw == NULL || raw[0] == 0) return;
	NSDictionary *q = [NSJSONSerialization JSONObjectWithData:[NSData dataWithBytes:raw length:strlen(raw)] options:0 error:nil];
	if (![q isKindOfClass:NSDictionary.class]) return;
	NSInteger n = [q[@"n"] integerValue];
	if (n == self.last) return;
	self.last = n;
	self.waiting = n;
	NSString *op = q[@"op"];
	if (self.name == nil) {
		[self answer:@"off"];
	} else if ([op isEqualToString:@"buy"]) {
		if (self.product == nil) {
			[self fetch];
			[self answer:@"soon"];
		} else if (![SKPaymentQueue canMakePayments]) {
			[self answer:@"barred"];
		} else {
			[SKPaymentQueue.defaultQueue addPayment:[SKPayment paymentWithProduct:self.product]];
		}
	} else if ([op isEqualToString:@"restore"]) {
		[SKPaymentQueue.defaultQueue restoreCompletedTransactions];
	} else {
		[self fetch];
		[self answer:@"ok"];
	}
}

- (void)productsRequest:(SKProductsRequest *)r didReceiveResponse:(SKProductsResponse *)a {
	dispatch_async(dispatch_get_main_queue(), ^{
		self.product = a.products.firstObject;
		self.asking = nil;
		[self tell];
	});
}

- (void)request:(SKRequest *)r didFailWithError:(NSError *)e {
	dispatch_async(dispatch_get_main_queue(), ^{ self.asking = nil; });
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)all {
	for (SKPaymentTransaction *t in all) {
		if (t.transactionState == SKPaymentTransactionStatePurchased || t.transactionState == SKPaymentTransactionStateRestored) {
			if ([t.payment.productIdentifier isEqualToString:self.name]) [NSUserDefaults.standardUserDefaults setBool:YES forKey:@"gh_full"];
			[queue finishTransaction:t];
			[self answer:@"owned"];
		} else if (t.transactionState == SKPaymentTransactionStateFailed) {
			BOOL no = t.error.code == SKErrorPaymentCancelled;
			[queue finishTransaction:t];
			[self answer:no ? @"cancelled" : @"failed"];
		} else if (t.transactionState == SKPaymentTransactionStateDeferred) {
			[self answer:@"asked"]; // a parent has to say yes first
		}
	}
}

- (void)paymentQueueRestoreCompletedTransactionsFinished:(SKPaymentQueue *)queue {
	[self answer:self.owned ? @"owned" : @"none"];
}

- (void)paymentQueue:(SKPaymentQueue *)queue restoreCompletedTransactionsFailedWithError:(NSError *)e {
	[self answer:@"failed"];
}

@end
