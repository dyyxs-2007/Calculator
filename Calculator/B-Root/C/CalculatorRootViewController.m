//
//  CalculatorRootViewController.m
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/23.
//

#import "CalculatorRootViewController.h"
#import "CalculatorEngine.h"
#import "BtnCollectionViewCell.h"
#import "RootView.h"

@interface CalculatorRootViewController () <UICollectionViewDelegate, UICollectionViewDataSource>
@property (nonatomic, strong) RootView *rootView;

@property (nonatomic, strong) CalculatorEngine *engine;
@property (nonatomic, strong) NSArray *btnText;
@end

@implementation CalculatorRootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupBar];
    [self setupData];
    [self setupCollectionView];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.rootView configWithAnswer:[self.engine input:@"AC"]];
    });
}

- (void)setupBar {
    UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
    appearance.backgroundColor = [UIColor blackColor];
    self.navigationItem.standardAppearance = appearance;
    self.navigationItem.scrollEdgeAppearance = appearance;
    
    UIBarButtonItem *list = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"list.bullet"] style:UIBarButtonItemStylePlain target:self action:@selector(tappedList)];
    list.tintColor = [UIColor systemOrangeColor];
    self.navigationItem.leftBarButtonItem = list;
}

- (void)setupCollectionView {
    self.rootView.collectionView.delegate = self;
    self.rootView.collectionView.dataSource = self;
    [self.rootView.collectionView registerClass:[BtnCollectionViewCell class] forCellWithReuseIdentifier:@"cell"];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.btnText.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    BtnCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"cell" forIndexPath:indexPath];
    NSInteger i = indexPath.item;
    BOOL isGray = indexPath.item < 4 ? YES : NO;
    BOOL isOrange = (i == 3 || i == 7 || i == 11 || i == 15 || i == 19) ? YES : NO;
    [cell configWithText:self.btnText[indexPath.item] isGray:isGray isOrange:isOrange];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSString *text = self.btnText[indexPath.item];
    [self.rootView configWithAnswer:[self.engine input:text]];
    BtnCollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
    [cell tapped];
}

- (void)tappedList {
    
}

- (void)fresh:(NSString *)answer {
    [self.rootView upLoad:answer];
}

- (void)clear {
    [self.rootView clearInput];
}

- (void)setupData {
    self.engine = [[CalculatorEngine alloc] init];
    __weak typeof(self) weakSelf = self;
    self.engine.upLoad = ^(NSString * _Nonnull answer) {
        [weakSelf fresh:answer];
    };
    self.engine.clear = ^() {
        [weakSelf clear];
    };
    self.btnText = @[
        @"AC",
        @"(",
        @")",
        @"÷",
        @"7",
        @"8",
        @"9",
        @"×",
        @"4",
        @"5",
        @"6",
        @"-",
        @"1",
        @"2",
        @"3",
        @"+",
        @"delete.left",
        @"0",
        @".",
        @"=",
    ];
}

- (void)loadView {
    self.rootView = [[RootView alloc] init];
    self.view = self.rootView;
}

@end
