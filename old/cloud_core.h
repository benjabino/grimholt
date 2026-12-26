// The shared shelf for Grimholt: open parties, the market and reports live in the app's own public
// iCloud database. The game writes a note in GH_CK_CMD, this answers in GH_CK_OUT, one at a time.
// It only wakes if the app was built with an iCloud container (GHCloud in Info.plist).
#import <CloudKit/CloudKit.h>

@interface GrimCloud : NSObject
@property(nonatomic, strong) CKContainer *box;
@property(nonatomic, strong) NSTimer *timer;
@property(nonatomic) NSInteger last;
@end

@implementation GrimCloud

- (instancetype)init {
	self = [super init];
	NSString *name = [NSBundle.mainBundle objectForInfoDictionaryKey:@"GHCloud"];
	if ([name isKindOfClass:NSString.class] && name.length) {
		@try {
			self.box = [CKContainer containerWithIdentifier:name];
		} @catch (NSException *x) {
			self.box = nil;
		}
	}
	if (self.box) setenv("GH_CK_HERE", "1", 1);
	return self;
}

- (void)answer:(NSInteger)n with:(NSDictionary *)d {
	dispatch_async(dispatch_get_main_queue(), ^{
		NSMutableDictionary *o = [d mutableCopy];
		o[@"n"] = @(n);
		NSData *j = [NSJSONSerialization dataWithJSONObject:o options:0 error:nil];
		if (j == nil) return;
		NSString *s = [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding];
		setenv("GH_CK_OUT", s.UTF8String, 1);
	});
}

- (void)fail:(NSInteger)n error:(NSError *)e {
	NSString *w = @"net";
	NSError *x = e;
	NSDictionary *part = e.userInfo[CKPartialErrorsByItemIDKey];
	if (e.code == CKErrorPartialFailure && [part isKindOfClass:NSDictionary.class] && part.count) x = part.allValues.firstObject;
	if ([x.domain isEqualToString:CKErrorDomain]) {
		if (x.code == CKErrorNotAuthenticated) w = @"signin";
		else if (x.code == CKErrorServerRecordChanged) w = @"late";
		else if (x.code == CKErrorUnknownItem) w = @"gone";
		else if (x.code == CKErrorRequestRateLimited || x.code == CKErrorZoneBusy || x.code == CKErrorServiceUnavailable) w = @"busy";
		else if (x.code == CKErrorPermissionFailure || x.code == CKErrorBadContainer || x.code == CKErrorMissingEntitlement || x.code == CKErrorInvalidArguments) w = @"setup";
	}
	[self answer:n with:@{@"error" : w, @"why" : x.localizedDescription ?: @""}];
}

- (void)ready:(CKDatabaseOperation *)op {
	CKOperationConfiguration *c = [CKOperationConfiguration new];
	c.qualityOfService = NSQualityOfServiceUserInitiated;
	c.timeoutIntervalForRequest = 9;
	c.timeoutIntervalForResource = 11;
	op.configuration = c;
	[self.box.publicCloudDatabase addOperation:op];
}

- (NSDictionary *)plain:(CKRecord *)r { // only words and whole numbers go back to the game
	NSMutableDictionary *o = [NSMutableDictionary dictionary];
	for (NSString *k in r.allKeys) {
		id v = r[k];
		if ([v isKindOfClass:NSString.class] || [v isKindOfClass:NSNumber.class]) o[k] = v;
	}
	o[@"id"] = r.recordID.recordName;
	o[@"age"] = @((NSInteger)MAX(0.0, -[(r.modificationDate ?: NSDate.date) timeIntervalSinceNow]));
	return o;
}

- (void)fill:(CKRecord *)r with:(NSDictionary *)f {
	for (NSString *k in f) {
		id v = f[k];
		if ([v isKindOfClass:NSNumber.class]) r[k] = @([v longLongValue]);
		else if ([v isKindOfClass:NSString.class]) r[k] = (NSString *)v;
	}
}

- (void)save:(CKRecord *)r policy:(CKRecordSavePolicy)p n:(NSInteger)n {
	CKModifyRecordsOperation *op = [[CKModifyRecordsOperation alloc] initWithRecordsToSave:@[ r ] recordIDsToDelete:nil];
	op.savePolicy = p;
	op.modifyRecordsCompletionBlock = ^(NSArray<CKRecord *> *saved, NSArray<CKRecordID *> *gone, NSError *e) {
		if (e) [self fail:n error:e];
		else [self answer:n with:@{@"ok" : @YES}];
	};
	[self ready:op];
}

- (void)look {
	const char *raw = getenv("GH_CK_CMD");
	if (raw == NULL || raw[0] == 0) return;
	NSDictionary *q = [NSJSONSerialization JSONObjectWithData:[NSData dataWithBytes:raw length:strlen(raw)] options:0 error:nil];
	if (![q isKindOfClass:NSDictionary.class]) return;
	NSInteger n = [q[@"n"] integerValue];
	if (n == self.last) return;
	self.last = n;
	if (self.box == nil) {
		[self answer:n with:@{@"error" : @"off"}];
		return;
	}
	@try {
		[self run:q n:n];
	} @catch (NSException *x) {
		[self answer:n with:@{@"error" : @"setup", @"why" : x.reason ?: @""}];
	}
}

- (void)run:(NSDictionary *)q n:(NSInteger)n {
	NSString *op = q[@"op"];
	CKRecordID *rid = [q[@"id"] isKindOfClass:NSString.class] ? [[CKRecordID alloc] initWithRecordName:q[@"id"]] : nil;
	if ([op isEqualToString:@"state"]) {
		[self.box accountStatusWithCompletionHandler:^(CKAccountStatus s, NSError *e) {
			[self answer:n with:@{@"in" : @(s == CKAccountStatusAvailable)}];
		}];
	} else if ([op isEqualToString:@"put"] && rid) { // my own record, written whole
		CKRecord *r = [[CKRecord alloc] initWithRecordType:q[@"type"] recordID:rid];
		[self fill:r with:q[@"f"]];
		[self save:r policy:[q[@"new"] boolValue] ? CKRecordSaveIfServerRecordUnchanged : CKRecordSaveAllKeys n:n];
	} else if ([op isEqualToString:@"del"] && rid) {
		CKModifyRecordsOperation *d = [[CKModifyRecordsOperation alloc] initWithRecordsToSave:nil recordIDsToDelete:@[ rid ]];
		d.modifyRecordsCompletionBlock = ^(NSArray<CKRecord *> *saved, NSArray<CKRecordID *> *gone, NSError *e) {
			if (e) [self fail:n error:e];
			else [self answer:n with:@{@"ok" : @YES}];
		};
		[self ready:d];
	} else if ([op isEqualToString:@"swap"] && rid) { // change one number, but only if nobody else did first
		[self.box.publicCloudDatabase fetchRecordWithID:rid completionHandler:^(CKRecord *r, NSError *e) {
			if (r == nil) {
				[self fail:n error:e];
				return;
			}
			if ([(NSNumber *)r[q[@"field"]] longLongValue] != [q[@"from"] longLongValue]) {
				[self answer:n with:@{@"error" : @"late"}];
				return;
			}
			[self fill:r with:q[@"f"]];
			[self save:r policy:CKRecordSaveIfServerRecordUnchanged n:n];
		}];
	} else if ([op isEqualToString:@"find"]) {
		NSMutableArray *ps = [NSMutableArray array];
		for (NSArray *w in q[@"where"]) {
			NSString *k = w[0], *c = w[1];
			id v = w[2];
			if ([v isKindOfClass:NSNumber.class]) v = @([v longLongValue]);
			if ([c isEqualToString:@"young"]) [ps addObject:[NSPredicate predicateWithFormat:@"modificationDate > %@", [NSDate dateWithTimeIntervalSinceNow:-[v doubleValue]]]];
			else if ([c isEqualToString:@"="]) [ps addObject:[NSPredicate predicateWithFormat:@"%K == %@", k, v]];
			else if ([c isEqualToString:@">="]) [ps addObject:[NSPredicate predicateWithFormat:@"%K >= %@", k, v]];
			else if ([c isEqualToString:@"<="]) [ps addObject:[NSPredicate predicateWithFormat:@"%K <= %@", k, v]];
		}
		CKQuery *cq = [[CKQuery alloc] initWithRecordType:q[@"type"] predicate:ps.count ? [NSCompoundPredicate andPredicateWithSubpredicates:ps] : [NSPredicate predicateWithValue:YES]];
		NSString *by = q[@"by"];
		if ([by isKindOfClass:NSString.class] && by.length) cq.sortDescriptors = @[ [NSSortDescriptor sortDescriptorWithKey:([by isEqualToString:@"age"] ? @"modificationDate" : by) ascending:[q[@"up"] boolValue]] ];
		CKQueryOperation *f = [[CKQueryOperation alloc] initWithQuery:cq];
		f.resultsLimit = MIN(60, MAX(1, [q[@"most"] integerValue]));
		NSMutableArray *rows = [NSMutableArray array];
		f.recordMatchedBlock = ^(CKRecordID *i, CKRecord *r, NSError *e) {
			if (r) @synchronized(rows) { [rows addObject:[self plain:r]]; }
		};
		f.queryCompletionBlock = ^(CKQueryCursor *more, NSError *e) {
			if (e) [self fail:n error:e];
			else @synchronized(rows) { [self answer:n with:@{@"rows" : [rows copy], @"more" : @(more != nil)}]; }
		};
		[self ready:f];
	} else {
		[self answer:n with:@{@"error" : @"op"}];
	}
}

@end
