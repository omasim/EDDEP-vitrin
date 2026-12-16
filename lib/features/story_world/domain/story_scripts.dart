import 'story.dart';
import 'story_step.dart';
import 'story_world.dart';

/// All stories. The closing sentences and songs are exactly as specified.
///
/// The religious content (call to prayer, ablution, prayer) must be reviewed
/// by a qualified person before release.
abstract final class StoryScripts {
  static Story of(StoryId id) => switch (id) {
    StoryId.seedAndFlower => seedAndFlower,
    StoryId.kite => kite,
    StoryId.picnic => picnic,
    StoryId.ball => ball,
    StoryId.ezan => ezan,
    StoryId.ablution => ablution,
    StoryId.prayer => prayer,
  };

  /// The story a touch on [world]'s island plays at once, with no page of doors
  /// in between; null for a world that shows its doors.
  static StoryId? directStoryOf(StoryWorld world) => switch (world) {
    StoryWorld.dailyBeauties => StoryId.picnic,
    StoryWorld.kindness => StoryId.ball,
    StoryWorld.discoverBeauty || StoryWorld.prayerGarden => null,
  };

  /// The three doors on each world's page, left to right.
  static List<StoryPortal> portalsOf(StoryWorld world) => switch (world) {
    StoryWorld.discoverBeauty => const <StoryPortal>[
      StoryPortal(StoryId.seedAndFlower, 'Tohum ve çiçek'),
      StoryPortal(StoryId.seedAndFlower, 'Kuş'),
      StoryPortal(StoryId.seedAndFlower, 'Kelebek', chapter: 1),
    ],
    StoryWorld.kindness => const <StoryPortal>[
      StoryPortal(StoryId.kite, 'Yardım etmek'),
      StoryPortal(StoryId.kite, 'Uçurtma ve sırayla oynamak', chapter: 1),
      StoryPortal(StoryId.kite, 'Arkadaşını dinlemek'),
    ],
    StoryWorld.dailyBeauties => const <StoryPortal>[
      StoryPortal(StoryId.picnic, 'Sofrayı hazırlamak'),
      StoryPortal(StoryId.picnic, 'Meyveleri paylaşmak', chapter: 1),
      StoryPortal(StoryId.picnic, 'Piknik sonrası toplamak', chapter: 2),
    ],
    StoryWorld.prayerGarden => const <StoryPortal>[
      StoryPortal(StoryId.ezan, 'Ezanı dinleyelim'),
      StoryPortal(StoryId.ablution, 'Abdest almayı öğrenelim'),
      StoryPortal(StoryId.prayer, 'Lila namaz kılıyor'),
    ],
  };

  // ---------------------------------------------------------------- seed
  //
  // "Küçük Tohumun Yolculuğu": Lila finds a seed, the child helps it find a
  // home, water and sun, and Blue Butterfly chooses a flower. The film clips
  // (`Clip`) play when bundled; otherwise the drawn scenes carry the story.

  static const Story seedAndFlower = Story(
    id: StoryId.seedAndFlower,
    chapters: <StoryChapter>[
      // Scenes 1–3: the home, the water and the sun.
      StoryChapter(<StoryStep>[
        SetScene('meadow'),
        PlayClip('walk'),
        Say(Speaker.lila, 'Aa! Burada minicik bir tohum var.'),
        SetScene('seedFound'),
        Say(Speaker.lila, 'Sanki kendine güzel bir yuva arıyor.'),
        Say(Speaker.lila, 'Sence tohum nerede rahatça büyüyebilir?'),
        SetScene('chooseHome'),
        Ask(
          id: 'home',
          mode: AskMode.choose,
          options: <StoryOption>[
            StoryOption('soil', 'soil', 'Yumuşak toprak'),
            StoryOption('leaf', 'leaf', 'Büyük yaprak'),
            StoryOption('stone', 'stone', 'Taş'),
          ],
          hints: <String, String>{
            'soil': 'Yumuşacık toprağa dokunabilirsin.',
            'leaf': 'Yumuşacık toprağa dokunabilirsin.',
            'stone': 'Yumuşacık toprağa dokunabilirsin.',
          },
          reactions: <String, List<StoryStep>>{
            'soil': <StoryStep>[
              Say(
                Speaker.lila,
                'Evet, yumuşak toprak güzel bir yuva olabilir!',
              ),
              SetScene('settled'),
              Mark('settled'),
              PlayClip('settle'),
            ],
            'leaf': _gentleSoil,
            'stone': _gentleSoil,
          },
        ),
        SetScene('needWater'),
        Say(
          Speaker.lila,
          'Tohumumuzun biraz suya ihtiyacı var. Ona birlikte yardım edelim mi?',
        ),
        Ask(
          id: 'rain',
          glowsFromStart: false,
          options: <StoryOption>[
            StoryOption('cloud', 'cloud', 'Yağmur bulutu'),
          ],
          hints: <String, String>{'cloud': 'Yağmur bulutuna dokunalım.'},
          reactions: <String, List<StoryStep>>{
            'cloud': <StoryStep>[
              SetScene('cloudSurprised'),
              // The film shows the cloud's surprise, the rain and the sprout.
              PlayClip('rain', say: Say(Speaker.lila, 'Pıt pıt yağmur geldi!')),
              SetScene('raining'),
              Mark('rain'),
              Mark('sprout'),
              SetScene('sprout'),
              Say(Speaker.lila, 'Bak! Tohumumuz uyandı.'),
            ],
          },
        ),
        SetScene('cloudsPart'),
        Pause(Duration(seconds: 2)),
        Say(Speaker.lila, 'Filizimizin yüzünü ne aydınlatıyor?'),
        SetScene('sunAsk'),
        Ask(
          id: 'sun',
          options: <StoryOption>[StoryOption('sun', 'sun', 'Güneş')],
          hints: <String, String>{'sun': 'Gülümseyen güneşe dokunalım.'},
          reactions: <String, List<StoryStep>>{
            'sun': <StoryStep>[
              SetScene('sunGlow'),
              Mark('sun'),
              Pause(Duration(seconds: 2)),
              SetScene('bud'),
              Mark('bud'),
              Pause(Duration(seconds: 2)),
              SetScene('bloom'),
              Mark('bloom'),
              Say(Speaker.lila, 'Güneş ışığı geldi. Çiçeğimiz açtı!'),
            ],
          },
        ),
      ]),
      // Scenes 4–6: Blue Butterfly, the song and the goodbye.
      StoryChapter(
        entryMarks: <String>{
          'settled',
          'rain',
          'sprout',
          'sun',
          'bud',
          'bloom',
        },
        <StoryStep>[
          SetScene('butterflyArrives'),
          Pause(Duration(seconds: 3)),
          Say(Speaker.lila, 'Mavi Kelebek de dinlenmek için bir çiçek arıyor.'),
          SetScene('twoFlowers'),
          Say(Speaker.lila, 'Sence hangi çiçeğe konsun?'),
          Ask(
            id: 'flower',
            mode: AskMode.choose,
            options: <StoryOption>[
              StoryOption('pink', 'flowerPink', 'Pembe çiçek'),
              StoryOption('yellow', 'flowerYellow', 'Sarı çiçek'),
            ],
            hints: <String, String>{
              'pink': 'Bir çiçek seçip kelebeğe dinlenecek yer gösterebiliriz.',
              'yellow':
                  'Bir çiçek seçip kelebeğe dinlenecek yer gösterebiliriz.',
            },
            reactions: <String, List<StoryStep>>{
              'pink': _butterflyLands,
              'yellow': _butterflyLands,
            },
          ),
          SetScene('songSeed'),
          Song(
            'song_seed',
            <String>[
              'Minik tohum uyandı,',
              'Yağmur ona su verdi.',
              'Güneş doğdu, çiçek açtı,',
              'Kelebek çiçeğe kondu.',
              'Allah doğayı ne güzel yaratmış,',
              'Ne güzel bir düzen kurmuş!',
            ],
            // A small movement for each verse: the seed wakes, rain falls, the
            // sun rises, the flower opens, the butterfly lands.
            lineScenes: <String>[
              'songSeed',
              'songRain',
              'songSun',
              'songBloom',
              'songButterfly',
              'songButterfly',
            ],
          ),
          SetScene('closing'),
          Say(
            Speaker.lila,
            'Bir tohum büyüdü, kelebek de güzel bir çiçek buldu.',
          ),
          Say(
            Speaker.lila,
            'Allah doğayı ne güzel yaratmış; çiçekler, kelebekler ve kuşlar bu güzel düzende birlikte yaşıyor.',
          ),
          Say(Speaker.lila, 'Benimle keşfettiğin için teşekkürler!'),
        ],
      ),
    ],
  );

  /// Gentle answer when the child chose the leaf or the stone: no error, the
  /// soil glows and Lila invites a touch on it.
  static const List<StoryStep> _gentleSoil = <StoryStep>[
    Say(
      Speaker.lila,
      'Burası da güzel görünüyor. Tohumun büyümesi için yumuşacık toprağı bulalım mı?',
    ),
    Ask(
      id: 'soilAgain',
      glowsFromStart: true,
      options: <StoryOption>[StoryOption('soil', 'soil', 'Yumuşak toprak')],
      hints: <String, String>{'soil': 'Parlayan toprağa dokunalım.'},
      reactions: <String, List<StoryStep>>{
        'soil': <StoryStep>[
          SetScene('settled'),
          Mark('settled'),
          PlayClip('settle'),
        ],
      },
    ),
  ];

  static const List<StoryStep> _butterflyLands = <StoryStep>[
    Mark('landed'),
    SetScene('butterflyLands'),
    Say(Speaker.lila, 'Ne güzel bir çiçek buldu!'),
    // Lila jumps for joy (plays only when this clip is bundled).
    PlayClip('joy'),
  ];

  // ---------------------------------------------------------------- kite

  static List<StoryStep> _helpEfe() => const <StoryStep>[
    SetScene('efeString'),
    Say(Speaker.lila, 'İp düğümlenmiş. Ucunu takip edip çözelim.'),
    Ask(
      id: 'string',
      ordered: true,
      options: <StoryOption>[
        StoryOption('knot1', 'knot', 'İpin ilk düğümü'),
        StoryOption('knot2', 'knot', 'İpin ikinci düğümü'),
        StoryOption('knot3', 'knot', 'İpin üçüncü düğümü'),
      ],
      hints: <String, String>{
        'knot1': 'İpin ucundan başlayalım.',
        'knot2': 'İpi takip et. Sıradaki düğüm parlıyor.',
        'knot3': 'Son düğüm kaldı!',
      },
      reactions: <String, List<StoryStep>>{
        'knot1': <StoryStep>[Mark('knot1')],
        'knot2': <StoryStep>[Mark('knot2')],
        'knot3': <StoryStep>[
          Mark('knot3'),
          SetScene('efeFree'),
          Say(Speaker.efe, 'Uçurtmam kurtuldu. Çok teşekkür ederim!'),
        ],
      },
    ),
    Mark('efeHelped'),
  ];

  static List<StoryStep> _helpMina() => const <StoryStep>[
    SetScene('minaKite'),
    Say(Speaker.lila, 'Mina’nın uçurtması yerde. Onu alalım.'),
    Ask(
      id: 'pick',
      options: <StoryOption>[StoryOption('pickUp', 'kite', 'Uçurtmayı al')],
      hints: <String, String>{'pickUp': 'Uçurtmaya dokun.'},
      reactions: <String, List<StoryStep>>{
        'pickUp': <StoryStep>[
          SetScene('minaFree'),
          Say(Speaker.mina, 'Uçurtmamı buldun, sağ ol!'),
        ],
      },
    ),
    Mark('minaHelped'),
  ];

  static const Story kite = Story(
    id: StoryId.kite,
    chapters: <StoryChapter>[
      StoryChapter(<StoryStep>[
        SetScene('yard'),
        Say(Speaker.lila, 'Bak, Efe’nin uçurtması alçak bir dala takıldı.'),
        Say(Speaker.efe, 'Uçurtmam dalda kaldı!'),
        Say(Speaker.mina, 'Benimki de yere düştü.'),
        Say(Speaker.lila, 'Önce kimin yanına gidelim?'),
        Ask(
          id: 'first',
          mode: AskMode.choose,
          options: <StoryOption>[
            StoryOption('efe', 'avatar:efe', 'Efe'),
            StoryOption('mina', 'avatar:mina', 'Mina'),
          ],
          reactions: <String, List<StoryStep>>{
            'efe': <StoryStep>[Say(Speaker.lila, 'Önce Efe’ye yardım edelim.')],
            'mina': <StoryStep>[
              Say(Speaker.lila, 'Önce Mina’ya yardım edelim.'),
            ],
          },
        ),
        Branch(_helpBothInOrder),
      ]),
      StoryChapter(
        entryMarks: <String>{'efeHelped', 'minaHelped'},
        <StoryStep>[
          SetScene('fly'),
          Say(Speaker.mina, 'Ben de uçurtma uçurmak istiyorum!'),
          Say(Speaker.lila, 'Nasıl oynayalım?'),
          Ask(
            id: 'play',
            mode: AskMode.choose,
            options: <StoryOption>[
              StoryOption('turns', 'turns', 'Sırayla'),
              StoryOption('together', 'together', 'Birlikte'),
            ],
            reactions: <String, List<StoryStep>>{
              'turns': <StoryStep>[
                SetScene('turns'),
                Say(
                  Speaker.lila,
                  'Önce Efe uçursun, sonra Mina uçursun. Sıra gelince herkes oynar.',
                ),
              ],
              'together': <StoryStep>[
                SetScene('together'),
                Say(
                  Speaker.lila,
                  'İkisi birlikte tutsun. Uçurtma daha da yükselsin!',
                ),
              ],
            },
          ),
          Song('song_kite', <String>[
            'El ele, el ele,',
            'Yardım ettik arkadaşla.',
            'Sıramız gelince oynarız,',
            'Gülüşleri paylaşırız.',
            'Birlikte, birlikte,',
            'Ne güzel oyun böyle!',
          ]),
          SetScene('end'),
          Say(
            Speaker.lila,
            'Herkes oyuna katılabildi. Allah’ın sevdiği güzel davranışlardan biri de birbirimize yardım etmek. Teşekkürler!',
          ),
        ],
      ),
    ],
  );

  static List<StoryStep> _helpBothInOrder(StoryChoices choices) {
    final bool minaFirst = choices['first'] == 'mina';
    return minaFirst
        ? <StoryStep>[..._helpMina(), ..._helpEfe()]
        : <StoryStep>[..._helpEfe(), ..._helpMina()];
  }

  // -------------------------------------------------------------- picnic
  //
  // A film that speaks by itself (Lila asks, the child touches the thing in the
  // picture). Three fruits go into the basket one by one; another fruit only
  // plays a little trick and Lila asks again. Then the walk, the blanket, the
  // meal and the tidying.

  static const Story picnic = Story(
    id: StoryId.picnic,
    chapters: <StoryChapter>[
      StoryChapter(<StoryStep>[
        PlayClip('picnic_intro'),
        Ask(
          id: 'apple',
          mode: AskMode.choose,
          answer: 'apple',
          options: <StoryOption>[
            StoryOption(
              'apple',
              'fruits',
              'Kırmızı elma',
              spot: FilmSpot(0.207, 0.827, 0.12, marked: false),
            ),
            StoryOption(
              'pear',
              'fruits',
              'Sarı armut',
              spot: FilmSpot(0.485, 0.813, 0.12, marked: false),
            ),
            StoryOption(
              'orange',
              'fruits',
              'Portakal',
              spot: FilmSpot(0.776, 0.813, 0.12, marked: false),
            ),
          ],
          reactions: <String, List<StoryStep>>{
            'apple': <StoryStep>[PlayClip('picnic_apple'), Mark('apple')],
            'pear': <StoryStep>[PlayClip('picnic_pearDance')],
            'orange': <StoryStep>[
              PlayClip('picnic_orange'),
              PlayClip('picnic_orangeBack'),
            ],
          },
        ),
        Ask(
          id: 'pear',
          mode: AskMode.choose,
          answer: 'pear',
          options: <StoryOption>[
            StoryOption(
              'pear',
              'fruits',
              'Sarı armut',
              spot: FilmSpot(0.471, 0.804, 0.12, marked: false),
            ),
            StoryOption(
              'orange',
              'fruits',
              'Portakal',
              spot: FilmSpot(0.751, 0.804, 0.12, marked: false),
            ),
          ],
          reactions: <String, List<StoryStep>>{
            'pear': <StoryStep>[PlayClip('picnic_pear'), Mark('pear')],
            'orange': <StoryStep>[PlayClip('picnic_orangeHide')],
          },
        ),
        Ask(
          id: 'orange',
          mode: AskMode.choose,
          answer: 'orange',
          options: <StoryOption>[
            StoryOption(
              'orange',
              'fruits',
              'Portakal',
              spot: FilmSpot(0.729, 0.791, 0.13, marked: false),
            ),
          ],
          reactions: <String, List<StoryStep>>{
            'orange': <StoryStep>[PlayClip('picnic_allIn'), Mark('orange')],
          },
        ),
        PlayClip('picnic_walk'),
        Ask(
          id: 'cloth',
          mode: AskMode.choose,
          answer: 'cloth',
          options: <StoryOption>[
            StoryOption(
              'cloth',
              'blanket',
              'Örtü',
              spot: FilmSpot(0.349, 0.703, 0.16, pulled: true),
            ),
          ],
        ),
        PlayClip('picnic_spread'),
      ]),
      StoryChapter(<StoryStep>[PlayClip('picnic_meal')]),
      StoryChapter(<StoryStep>[PlayClip('picnic_tidy')]),
    ],
  );

  // ---------------------------------------------------------------- ball
  //
  // A film that speaks by itself. In the park the two friends take turns on
  // the slide; then the child finds the red, blue and yellow balls for the
  // basket, and a new friend joins the game. In each question the right ball
  // is listed last so that its touch circle lies on top of its neighbours.

  static const Story ball = Story(
    id: StoryId.ball,
    chapters: <StoryChapter>[
      StoryChapter(<StoryStep>[
        PlayClip('park_intro'),
        Ask(
          id: 'red',
          mode: AskMode.choose,
          answer: 'red',
          options: <StoryOption>[
            StoryOption('blue', 'ball', 'Mavi top', spot: _blueBall),
            StoryOption('yellow', 'ball', 'Sarı top', spot: _yellowBall),
            StoryOption('red', 'ball', 'Kırmızı top', spot: _redBall),
          ],
          reactions: <String, List<StoryStep>>{
            'red': <StoryStep>[PlayClip('park_red'), Mark('red')],
            'blue': <StoryStep>[PlayClip('park_again')],
            'yellow': <StoryStep>[PlayClip('park_again')],
          },
        ),
        Ask(
          id: 'blue',
          mode: AskMode.choose,
          answer: 'blue',
          options: <StoryOption>[
            StoryOption('yellow', 'ball', 'Sarı top', spot: _yellowBall),
            StoryOption('blue', 'ball', 'Mavi top', spot: _blueBall),
          ],
          reactions: <String, List<StoryStep>>{
            'blue': <StoryStep>[PlayClip('park_blue'), Mark('blue')],
            'yellow': <StoryStep>[PlayClip('park_askBlue')],
          },
        ),
        Ask(
          id: 'yellow',
          mode: AskMode.choose,
          answer: 'yellow',
          options: <StoryOption>[
            StoryOption('yellow', 'ball', 'Sarı top', spot: _yellowBall),
          ],
          reactions: <String, List<StoryStep>>{
            'yellow': <StoryStep>[PlayClip('park_yellow'), Mark('yellow')],
          },
        ),
      ]),
      StoryChapter(<StoryStep>[PlayClip('park_play')]),
    ],
  );

  /// The three balls on the bench of the park film.
  static const FilmSpot _redBall = FilmSpot(0.703, 0.527, 0.065, marked: false);
  static const FilmSpot _blueBall = FilmSpot(
    0.797,
    0.531,
    0.065,
    marked: false,
  );
  static const FilmSpot _yellowBall = FilmSpot(
    0.891,
    0.535,
    0.065,
    marked: false,
  );

  // ---------------------------------------------------------------- ezan

  static const Story ezan = Story(
    id: StoryId.ezan,
    chapters: <StoryChapter>[
      StoryChapter(<StoryStep>[
        SetScene('lanternGarden'),
        Pause(Duration(seconds: 4)),
        Say(
          Speaker.lila,
          'Bak, ne güzel bir ses yükseliyor. Ezan okunuyor; haydi birlikte dinleyelim.',
        ),
        SetScene('listening'),
        Recording('ezan', fallbackSilence: Duration(seconds: 15)),
        SetScene('lanternGarden'),
        Say(
          Speaker.mina,
          'Lila, ezan namaz vaktinin geldiğini haber veriyor, değil mi?',
        ),
        Say(Speaker.lila, 'Evet, namaz vaktinin geldiğini haber veriyor.'),
        Say(
          Speaker.lila,
          'Şimdi huzurlu bir namaz köşesi hazırlayalım. Bana yardım eder misin?',
        ),
        Ask(
          id: 'place',
          mode: AskMode.choose,
          options: <StoryOption>[
            StoryOption('tree', 'placeTree', 'Ağacın altı'),
            StoryOption('fountain', 'placeFountain', 'Çeşmenin yanı'),
            StoryOption('flowers', 'placeFlowers', 'Çiçeklerin yanı'),
          ],
          reactions: <String, List<StoryStep>>{
            'tree': <StoryStep>[
              SetScene('cornerTree'),
              Say(Speaker.lila, 'Burası temiz ve sakin.'),
            ],
            'fountain': <StoryStep>[
              SetScene('cornerFountain'),
              Say(Speaker.lila, 'Burası temiz ve sakin.'),
            ],
            'flowers': <StoryStep>[
              SetScene('cornerFlowers'),
              Say(Speaker.lila, 'Burası temiz ve sakin.'),
            ],
          },
        ),
        Ask(
          id: 'corner',
          ordered: true,
          options: <StoryOption>[
            StoryOption('mat', 'mat', 'Seccade'),
            StoryOption('lantern', 'lantern', 'Fener'),
          ],
          hints: <String, String>{
            'mat': 'Önce seccadeyi serelim.',
            'lantern': 'Feneri yakına koyalım.',
          },
          reactions: <String, List<StoryStep>>{
            'mat': <StoryStep>[
              Mark('mat'),
              Say(Speaker.lila, 'Seccadeyi serdik.'),
            ],
            'lantern': <StoryStep>[
              Mark('lantern'),
              Say(Speaker.lila, 'Fener de yanında. Ne huzurlu bir köşe oldu!'),
            ],
          },
        ),
        SetScene('end'),
      ]),
    ],
  );

  // ------------------------------------------------------------ ablution

  static const Story ablution = Story(
    id: StoryId.ablution,
    chapters: <StoryChapter>[
      StoryChapter(<StoryStep>[
        SetScene('fountain'),
        Say(
          Speaker.mina,
          'Önce hangi yerimizi yıkıyorduk? Bize yardım eder misin?',
        ),
        Ask(
          id: 'order',
          ordered: true,
          options: <StoryOption>[
            StoryOption('hands', 'hands', 'Eller'),
            StoryOption('mouthNose', 'mouthNose', 'Ağız ve burun'),
            StoryOption('face', 'face', 'Yüz'),
            StoryOption('arms', 'arms', 'Dirseklerle birlikte kollar'),
            StoryOption('head', 'head', 'Baş'),
            StoryOption('feet', 'feet', 'Bileklerle birlikte ayaklar'),
          ],
          hints: <String, String>{
            'hands': 'Önce ellerimizle başlıyoruz.',
            'mouthNose': 'Sırada ağzımız ve burnumuz var.',
            'face': 'Sırada yüzümüz var.',
            'arms': 'Sırada kollarımız var. Dirseklere kadar yıkıyoruz.',
            'head': 'Sırada başımız var. Onu ıslak elle mesh ediyoruz.',
            'feet':
                'Son olarak ayaklarımız var. Bileklerle birlikte yıkıyoruz.',
          },
          reactions: <String, List<StoryStep>>{
            'hands': <StoryStep>[
              Mark('hands'),
              Say(Speaker.lila, 'Önce ellerimizi yıkıyoruz.'),
            ],
            'mouthNose': <StoryStep>[
              Mark('mouthNose'),
              Say(Speaker.lila, 'Sonra ağzımızı ve burnumuzu yıkıyoruz.'),
            ],
            'face': <StoryStep>[
              Mark('face'),
              Say(Speaker.lila, 'Yüzümüzü yıkıyoruz.'),
            ],
            'arms': <StoryStep>[
              Mark('arms'),
              Say(Speaker.lila, 'Kollarımızı dirseklere kadar yıkıyoruz.'),
            ],
            'head': <StoryStep>[
              Mark('head'),
              Say(Speaker.lila, 'Başımıza ıslak elle mesh ediyoruz.'),
            ],
            'feet': <StoryStep>[
              Mark('feet'),
              Say(Speaker.lila, 'Ayaklarımızı bileklerle birlikte yıkıyoruz.'),
            ],
          },
        ),
        Say(Speaker.mina, 'Şimdi sırayı öğrendim. Teşekkür ederim Lila!'),
        Song('song_ablution', <String>[
          'Önce eller: şıp şıp şıp!',
          'Ağız, burun: pıt pıt pıt!',
          'Yüzümüzü yıkarız,',
          'Kolları dirseğe dek yıkarız.',
          'Başımıza mesh ederiz,',
          'Ayakları bileklerle yıkarız.',
          'Şıp şıp, sıra sıra,',
          'Namaza hazırlanırız!',
        ]),
        SetScene('end'),
      ]),
    ],
  );

  // -------------------------------------------------------------- prayer

  static const Story prayer = Story(
    id: StoryId.prayer,
    chapters: <StoryChapter>[
      StoryChapter(<StoryStep>[
        SetScene('mat'),
        Say(
          Speaker.lila,
          'Şimdi namaz kılacağım. İstersen beni izleyebilir ya da bahçedeki yıldızları sessizce seyredebilirsin.',
        ),
        Ask(
          id: 'view',
          mode: AskMode.choose,
          options: <StoryOption>[
            StoryOption('watch', 'watch', 'Lila’yı izle'),
            StoryOption('stars', 'stars', 'Yıldızları seyret'),
          ],
          reactions: <String, List<StoryStep>>{
            'watch': <StoryStep>[SetScene('praying')],
            'stars': <StoryStep>[SetScene('starsView')],
          },
        ),
        Pause(Duration(seconds: 10)),
        SetScene('end'),
      ]),
    ],
  );
}
