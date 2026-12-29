#import <UIKit/UIKit.h>

@interface QuranViewController : UIViewController
@property (nonatomic, strong) UIWebView *webView;
@property (nonatomic, strong) NSArray<NSDictionary *> *surahs;
@property (nonatomic, assign) NSInteger currentIndex;
@property (nonatomic, assign) BOOL tajweedEnabled;
@property (nonatomic, strong) UIBarButtonItem *surahButton;
@property (nonatomic, strong) UIBarButtonItem *tajweedButton;
@end

@implementation QuranViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.09 blue:0.11 alpha:1.0];
    self.tajweedEnabled = YES;
    self.currentIndex = 0;

    [self loadQuranData];

    // В верхней панели ровно 2 кнопки: выбор суры и переключатель Таджвида
    self.surahButton = [[UIBarButtonItem alloc] initWithTitle:@"Сура"
                                                        style:UIBarButtonItemStylePlain
                                                       target:self
                                                       action:@selector(showSurahPicker)];

    self.tajweedButton = [[UIBarButtonItem alloc] initWithTitle:@"Таджвид: ВКЛ"
                                                          style:UIBarButtonItemStylePlain
                                                         target:self
                                                         action:@selector(toggleTajweed)];

    self.navigationItem.leftBarButtonItem = self.surahButton;
    self.navigationItem.rightBarButtonItem = self.tajweedButton;

    self.webView = [[UIWebView alloc] initWithFrame:self.view.bounds];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.backgroundColor = [UIColor colorWithRed:0.08 green:0.09 blue:0.11 alpha:1.0];
    self.webView.opaque = NO;
    [self.view addSubview:self.webView];

    [self renderCurrentSurah];
}

- (void)loadQuranData {
    NSString *path = [[NSBundle mainBundle] pathForResource:@"quran" ofType:@"json"];
    if (path) {
        NSData *data = [NSData dataWithContentsOfFile:path];
        if (data) {
            NSError *err = nil;
            id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&err];
            if (!err && [json isKindOfClass:[NSArray class]]) {
                self.surahs = json;
            }
        }
    }

    // Заглушка, если quran.json ещё не заполнен всеми сурами
    if (!self.surahs || self.surahs.count == 0) {
        self.surahs = @[
            @{
                @"number": @1,
                @"name": @"Al-Fatihah",
                @"text": @"بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ﴿١﴾ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ﴿٢﴾",
                @"tajweed": @"<span class='g'>بِسْمِ</span> <span class='m'>اللَّهِ</span> الرَّحْمَٰنِ الرَّحِيمِ ﴿١﴾ الْحَمْدُ لِلَّهِ رَبِّ <span class='q'>الْعَالَمِينَ</span> ﴿٢﴾"
            }
        ];
    }
}

- (void)renderCurrentSurah {
    if (self.surahs.count == 0) return;

    NSDictionary *surah = self.surahs[self.currentIndex];
    NSString *name = surah[@"name"] ?: @"Quran";
    NSNumber *number = surah[@"number"] ?: @(self.currentIndex + 1);
    self.title = [NSString stringWithFormat:@"%@. %@", number, name];

    NSString *body = self.tajweedEnabled
        ? (surah[@"tajweed"] ?: surah[@"text"] ?: @"")
        : (surah[@"text"] ?: @"");

    NSString *html = [NSString stringWithFormat:
        @"<!DOCTYPE html><html dir='rtl' lang='ar'><head><meta charset='utf-8'>"
         "<meta name='viewport' content='width=device-width, initial-scale=1.0'>"
         "<style>"
         "body { background:#14171c; color:#f2f4f8; font-family:-apple-system,serif; "
         "       font-size:32px; line-height:2.1; padding:24px 32px; text-align:justify; }"
         ".g { color:#4ade80; } /* Гунна */"
         ".q { color:#60a5fa; } /* Калькаля */"
         ".m { color:#f472b6; } /* Мадд */"
         ".i { color:#fbbf24; } /* Идгам/Ихфа */"
	 ".s { color:#AAAAAA; }"
         "</style></head><body>%@</body></html>",
        body
    ];

    [self.webView loadHTMLString:html baseURL:nil];
}

- (void)toggleTajweed {
    self.tajweedEnabled = !self.tajweedEnabled;
    self.tajweedButton.title = self.tajweedEnabled ? @"Таджвид: ВКЛ" : @"Таджвид: ВЫКЛ";
    [self renderCurrentSurah];
}

- (void)showSurahPicker {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Выбор суры"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];

    for (NSInteger i = 0; i < (NSInteger)self.surahs.count; i++) {
        NSDictionary *surah = self.surahs[i];
        NSString *title = [NSString stringWithFormat:@"%@. %@", surah[@"number"], surah[@"name"]];
        UIAlertAction *action = [UIAlertAction actionWithTitle:title
                                                         style:UIAlertActionStyleDefault
                                                       handler:^(UIAlertAction *a) {
            self.currentIndex = i;
            [self renderCurrentSurah];
        }];
        [sheet addAction:action];
    }

    // Обязательно для iPad, иначе ActionSheet крашится
    sheet.popoverPresentationController.barButtonItem = self.surahButton;
    [self presentViewController:sheet animated:YES completion:nil];
}

@end

@interface QuranAppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation QuranAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];

    QuranViewController *vc = [[QuranViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.navigationBar.barStyle = UIBarStyleBlack;
    nav.navigationBar.tintColor = [UIColor colorWithRed:0.30 green:0.85 blue:0.50 alpha:1.0];

    self.window.rootViewController = nav;
    [self.window makeKeyAndVisible];
    return YES;
}

@end