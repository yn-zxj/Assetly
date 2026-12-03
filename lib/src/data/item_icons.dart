// Unified offline warm matte isometric 3D clay icon catalog (199 icons across
// 8 balanced Chinese household categories), bundled in assets/icons_3d/*.webp.

class IconSpec {
  const IconSpec(
    this.slug,
    this.glyph,
    this.label,
    this.category,
    this.keywords,
  );

  final String slug;
  final String glyph;
  final String label;
  final String category;
  final String keywords;
}

const iconCategoryLabels = <String, String>{
  'digital': '数码',
  'appliance': '家电',
  'home': '家居',
  'kitchen': '厨具',
  'daily': '日用',
  'health': '健康',
  'apparel': '服饰',
  'hobby': '出行爱好',
};

const itemIconSpecs = <IconSpec>[
  // ================= 数码 (digital — 28) =================
  IconSpec(
    'laptop',
    '💻',
    '笔记本电脑',
    'digital',
    '电脑,笔记本,macbook,pc,工作 laptop,notebook,computer',
  ),
  IconSpec(
    'monitor',
    '🖥️',
    '显示器',
    'digital',
    '屏幕,台式电脑,4k,2k,外接屏 monitor,display,desktop,screen',
  ),
  IconSpec(
    'tablet',
    '📱',
    '平板电脑',
    'digital',
    '平板,ipad,pad,matepad,学习 tablet,ipad',
  ),
  IconSpec(
    'smartphone',
    '📱',
    '手机',
    'digital',
    '电话,智能机,iphone,小米,华为 phone,mobile,smartphone',
  ),
  IconSpec(
    'tws_earbuds',
    '🎧',
    '无线耳机',
    'digital',
    '真无线,蓝牙耳机,airpods,freeclip,降噪 earbuds,tws,airpods',
  ),
  IconSpec(
    'headphones',
    '🎧',
    '头戴耳机',
    'digital',
    '耳机,音乐,降噪,音频 headphone,headset,audio',
  ),
  IconSpec(
    'smart_speaker',
    '🔊',
    '智能音箱',
    'digital',
    '音箱,天猫精灵,小爱同学,小度,homepod,音响 smart speaker,voice',
  ),
  IconSpec(
    'router',
    '📡',
    '路由器',
    'digital',
    'wifi,网络,无线,宽带,网关,光猫 router,wifi,network',
  ),
  IconSpec(
    'mini_pc_nas',
    '🖥️',
    '小主机/NAS',
    'digital',
    '主机,服务器,nas,mac mini,软路由,存储 server,nas,minipc',
  ),
  IconSpec(
    'desktop_tower',
    '🖥️',
    '台式主机',
    'digital',
    '主机,电脑,机箱,pc,工作站,电竞 desktop,tower,pc',
  ),
  IconSpec('camera', '📷', '相机', 'digital', '拍照,摄影,微单,单反,摄像机 camera,photo,slr'),
  IconSpec(
    'camera_lens',
    '📷',
    '相机镜头',
    'digital',
    '镜头,定焦,变焦,摄影,光学 lens,camera,optics',
  ),
  IconSpec(
    'keyboard',
    '⌨️',
    '机械键盘',
    'digital',
    '键盘,电脑,外设,打字 keyboard,mechanical',
  ),
  IconSpec('mouse', '🖱️', '鼠标', 'digital', '无线鼠标,电脑,外设 mouse,computer'),
  IconSpec(
    'smartwatch',
    '⌚',
    '智能手表',
    'digital',
    '手表,腕表,手环,穿戴,apple watch watch,smartwatch',
  ),
  IconSpec(
    'game_console',
    '🎮',
    '掌机/游戏机',
    'digital',
    '游戏机,switch,掌机,steam deck handheld,switch,console',
  ),
  IconSpec(
    'power_bank',
    '🔋',
    '充电宝',
    'digital',
    '移动电源,电池,快充,续航 power bank,charger',
  ),
  IconSpec('drone', '🛸', '无人机', 'digital', '航拍,大疆,dji,飞行器 drone,uav'),
  IconSpec(
    'ssd_drive',
    '💾',
    '移动硬盘/SSD',
    'digital',
    '存储,固态,硬盘,备份,移动固态 ssd,drive,storage',
  ),
  IconSpec(
    'usb_hub',
    '🔌',
    '扩展坞/U盘',
    'digital',
    '扩展坞,usb,集线器,转接,读卡器,优盘 usb,hub,dock',
  ),
  IconSpec(
    'charger_gan',
    '🔌',
    '充电头/氮化镓',
    'digital',
    '充电器,氮化镓,快充,gan,电源适配器 charger,gan,adapter',
  ),
  IconSpec(
    'power_strip',
    '🔌',
    '插线板/排插',
    'digital',
    '排插,插座,延长线,电源,接线板,插头 power strip,extension',
  ),
  IconSpec('printer', '🖨️', '打印机', 'digital', '打印,扫描,办公,喷墨,激光 printer,office'),
  IconSpec(
    'e_reader',
    '📖',
    '电纸书/Kindle',
    'digital',
    '阅读器,墨水屏,电子书,kindle e-reader,kindle',
  ),
  IconSpec(
    'stylus_pen',
    '✏️',
    '手写笔/触控笔',
    'digital',
    'apple pencil,触控笔,电磁笔,绘图笔 stylus,pen,pencil',
  ),
  IconSpec('tripod', '🔧', '三脚架', 'digital', '支架,云台,摄影,稳定器 tripod,stand'),
  IconSpec(
    'microphone',
    '🎤',
    '麦克风',
    'digital',
    '话筒,录音,直播,k歌,播客 mic,microphone',
  ),
  IconSpec(
    'vr_headset',
    '🥽',
    'VR/AR头显',
    'digital',
    '虚拟现实,头显,眼镜,沉浸 vr,headset,ar',
  ),

  // ================= 家电 (appliance — 28) =================
  IconSpec(
    'fridge',
    '🧊',
    '冰箱',
    'appliance',
    '电冰箱,冷藏,冷冻,冰柜 fridge,refrigerator',
  ),
  IconSpec(
    'washer',
    '🧺',
    '洗衣机',
    'appliance',
    '滚筒,烘干机,洗烘一体 washer,washing machine',
  ),
  IconSpec(
    'air_conditioner',
    '❄️',
    '空调',
    'appliance',
    '制冷,暖气,挂机,柜机,新风 air conditioner,ac',
  ),
  IconSpec('microwave', '♨️', '微波炉', 'appliance', '加热,光波炉,厨房家电 microwave,oven'),
  IconSpec(
    'toaster',
    '🍞',
    '多士炉/面包机',
    'appliance',
    '吐司机,早餐机,烘焙 toaster,bread maker',
  ),
  IconSpec(
    'rice_cooker',
    '🍚',
    '电饭煲',
    'appliance',
    '电饭锅,压力锅,炖锅,做饭 rice cooker,pot',
  ),
  IconSpec(
    'coffee_maker',
    '☕',
    '咖啡机',
    'appliance',
    '意式,美式,胶囊咖啡机,研磨 coffee maker,espresso',
  ),
  IconSpec(
    'hair_dryer',
    '💨',
    '吹风机',
    'appliance',
    '电吹风,高速吹风机,美发 hair dryer,blower',
  ),
  IconSpec(
    'air_purifier',
    '🌬️',
    '空气净化器',
    'appliance',
    '净化器,除甲醛,加湿器,除湿机 air purifier,humidifier',
  ),
  IconSpec(
    'robot_vacuum',
    '🤖',
    '扫地机器人',
    'appliance',
    '扫拖一体,吸尘器,洗地机,石头,科沃斯,追觅 robot vacuum',
  ),
  IconSpec(
    'water_purifier',
    '💧',
    '净水器',
    'appliance',
    '饮水机,即热饮水机,直饮,滤芯 water purifier',
  ),
  IconSpec(
    'electric_kettle',
    '🫖',
    '电水壶',
    'appliance',
    '烧水壶,恒温壶,养生壶,茶壶 kettle,teapot',
  ),
  IconSpec(
    'dishwasher',
    '🍽️',
    '洗碗机',
    'appliance',
    '消毒柜,厨具,餐具,碗碟 dishwasher,kitchen',
  ),
  IconSpec(
    'projector',
    '📽️',
    '投影仪',
    'appliance',
    '家庭影院,幕布,投影,观影 projector,cinema',
  ),
  IconSpec('tv', '📺', '电视', 'appliance', '屏幕,影音,客厅,智慧屏 tv,television'),
  IconSpec('fan', '🌀', '电风扇', 'appliance', '空气循环扇,风扇,降温 fan,electric fan'),
  IconSpec('air_fryer', '🍟', '空气炸锅', 'appliance', '炸锅,无油,薯条,厨房家电 air fryer'),
  IconSpec('oven', '🔥', '烤箱', 'appliance', '烘焙,烤面包,烘烤,厨房 oven,baking'),
  IconSpec(
    'induction_cooker',
    '🍳',
    '电磁炉',
    'appliance',
    '灶台,电磁灶,火锅,加热 induction,cooktop',
  ),
  IconSpec(
    'blender',
    '🥤',
    '破壁机/榨汁机',
    'appliance',
    '豆浆机,果汁机,搅拌机,料理机 blender,juicer',
  ),
  IconSpec('humidifier', '💧', '加湿器', 'appliance', '雾化,保湿,空气,补水 humidifier'),
  IconSpec(
    'dehumidifier',
    '🌫️',
    '除湿机',
    'appliance',
    '抽湿,干燥,防潮,梅雨 dehumidifier',
  ),
  IconSpec('heater', '🔥', '取暖器', 'appliance', '暖风机,电暖气,加热,冬季 heater'),
  IconSpec(
    'vacuum_stick',
    '🧹',
    '无线吸尘器',
    'appliance',
    '吸尘器,手持,戴森,清洁 stick vacuum',
  ),
  IconSpec(
    'garment_steamer',
    '👔',
    '挂烫机/熨斗',
    'appliance',
    '熨烫,蒸汽,衣物护理 steamer,iron',
  ),
  IconSpec('range_hood', '🌫️', '抽油烟机', 'appliance', '油烟机,厨房,排风,灶台 range hood'),
  IconSpec(
    'water_heater',
    '🚿',
    '热水器',
    'appliance',
    '燃气热水器,电热水器,卫浴 water heater',
  ),
  IconSpec('clothes_dryer', '🧺', '烘干机', 'appliance', '干衣机,衣物,洗烘 dryer'),

  // ================= 家居 (home — 32) =================
  IconSpec(
    'desk',
    '🪑',
    '书桌/办公桌',
    'home',
    '桌子,升降桌,电脑桌,工作台 desk,table,workstation',
  ),
  IconSpec('chair', '🪑', '椅子', 'home', '人体工学椅,座椅,餐椅,凳子 chair,seat,ergonomic'),
  IconSpec('sofa', '🛋️', '沙发', 'home', '客厅,家具,躺椅 couch,sofa,living room'),
  IconSpec('bed', '🛏️', '床/床垫', 'home', '卧室,家具,寝具,睡眠 bed,mattress'),
  IconSpec('wardrobe', '🚪', '衣柜', 'home', '衣橱,衣帽间,家具,收纳 wardrobe,closet'),
  IconSpec(
    'bookshelf',
    '📚',
    '书架/置物架',
    'home',
    '货架,展示柜,收纳架,储物架 bookshelf,shelf',
  ),
  IconSpec(
    'file_cabinet',
    '🗄️',
    '收纳柜/抽屉',
    'home',
    '柜子,抽屉,文件柜,储物柜,桌子 cabinet,drawer',
  ),
  IconSpec('lamp', '💡', '台灯/灯具', 'home', '护眼灯,落地灯,灯泡,照明 lamp,desk lamp,light'),
  IconSpec(
    'plant',
    '🪴',
    '绿植/盆栽',
    'home',
    '植物,多肉,花卉,园艺 plant,potted plant,cactus',
  ),
  IconSpec('curtain', '🪟', '窗帘/窗户', 'home', '窗户,阳台,遮光帘,家纺 curtain,window'),
  IconSpec(
    'storage_box',
    '📦',
    '收纳箱',
    'home',
    '整理箱,收纳盒,储物盒 storage box,container',
  ),
  IconSpec('house', '🏠', '家/住宅', 'home', '房子,卧室,客厅,空间 house,home,room'),
  IconSpec(
    'office_building',
    '🏢',
    '公司/办公',
    'home',
    '办公室,工位,写字楼,空间 office,building',
  ),
  IconSpec('key', '🔑', '钥匙', 'home', '门卡,门禁,车钥匙,解锁 key,access'),
  IconSpec('pin', '📍', '空间/位置', 'home', '定位,地点,收纳空间,图钉 pin,location,space'),
  IconSpec('dining_table', '🍽️', '餐桌', 'home', '饭桌,餐桌,餐厅,家具 dining table'),
  IconSpec('coffee_table', '🪑', '茶几', 'home', '客厅,矮桌,边几 coffee table'),
  IconSpec('nightstand', '🗄️', '床头柜', 'home', '床边柜,小柜子,卧室 nightstand'),
  IconSpec('shoe_rack', '👟', '鞋柜/鞋架', 'home', '玄关,鞋架,收纳 shoe rack'),
  IconSpec('stool', '🪑', '凳子', 'home', '圆凳,矮凳,吧凳 stool'),
  IconSpec('mirror', '🪞', '镜子', 'home', '穿衣镜,全身镜,化妆镜 mirror'),
  IconSpec('pillow', '🛏️', '枕头', 'home', '枕芯,睡眠,床上用品 pillow'),
  IconSpec('blanket', '🛌', '被子/毛毯', 'home', '被芯,羽绒被,毯子 blanket,quilt'),
  IconSpec('rug', '🧶', '地毯', 'home', '地垫,毛毯,客厅 rug,carpet'),
  IconSpec(
    'painting_frame',
    '🖼️',
    '装饰画',
    'home',
    '挂画,相框,艺术,墙面 painting,frame,art',
  ),
  IconSpec('trash_can', '🗑️', '垃圾桶', 'home', '垃圾篓,清洁,日用 trash can'),
  IconSpec('clothes_hanger', '🧥', '衣架', 'home', '挂衣架,晾衣,收纳 hanger'),
  IconSpec(
    'smart_thermostat',
    '🌡️',
    '温湿度计',
    'home',
    '温度计,湿度计,环境监测 thermostat,hygrometer',
  ),
  IconSpec('storage_basket', '🧺', '收纳篮', 'home', '脏衣篮,藤篮,置物 basket,laundry'),
  IconSpec('safe_box', '🔐', '保险箱', 'home', '保险柜,贵重物品,安全 safe,lockbox'),
  IconSpec('smart_lock', '🔒', '智能门锁', 'home', '指纹锁,密码锁,门锁 smart lock'),
  IconSpec(
    'security_camera',
    '📹',
    '监控摄像头',
    'home',
    '摄像头,安防,看家 security camera',
  ),

  // ================= 厨具 (kitchen — 12) =================
  IconSpec(
    'coffee_cup',
    '☕',
    '咖啡杯/马克杯',
    'kitchen',
    '杯子,热饮,咖啡,水杯 coffee,mug,cup',
  ),
  IconSpec('thermos', '🥤', '保温杯', 'kitchen', '水壶,焖烧杯,随行杯 thermos,bottle'),
  IconSpec(
    'frying_pan',
    '🍳',
    '平底锅/炒锅',
    'kitchen',
    '煎锅,铁锅,不粘锅,厨具 frying pan,wok',
  ),
  IconSpec('soup_pot', '🍲', '汤锅/炖锅', 'kitchen', '砂锅,珐琅锅,高压锅,炖煮 soup pot,stew'),
  IconSpec(
    'knife_block',
    '🔪',
    '菜刀砧板',
    'kitchen',
    '厨刀,刀架,菜板,切菜 knife,cutting board',
  ),
  IconSpec(
    'bowl_chopsticks',
    '🥢',
    '碗筷餐具',
    'kitchen',
    '饭碗,筷子,餐具,瓷碗 bowl,chopsticks',
  ),
  IconSpec('wine_glass', '🍷', '酒杯', 'kitchen', '红酒杯,高脚杯,酒具 wine glass'),
  IconSpec('tea_set', '🫖', '茶具', 'kitchen', '茶壶,茶杯,功夫茶,泡茶 tea set,teapot'),
  IconSpec(
    'lunch_box',
    '🍱',
    '饭盒/便当',
    'kitchen',
    '便当盒,保温饭盒,午餐 lunch box,bento',
  ),
  IconSpec(
    'spice_jar',
    '🧂',
    '调味罐',
    'kitchen',
    '调料瓶,盐罐,香料 seasoning,spice jar',
  ),
  IconSpec(
    'baking_set',
    '🥐',
    '烘焙工具',
    'kitchen',
    '擀面杖,打蛋器,烤盘,烘焙 baking,rolling pin',
  ),
  IconSpec(
    'kitchen_utensils',
    '🍴',
    '厨具/锅铲',
    'kitchen',
    '锅铲,汤勺,打蛋器,厨具 utensils,spatula',
  ),

  // ================= 日用 (daily — 31) =================
  IconSpec(
    'electric_toothbrush',
    '🪥',
    '电动牙刷',
    'daily',
    '牙刷,冲牙器,口腔,洗漱 toothbrush,dental,bath',
  ),
  IconSpec(
    'skincare',
    '🧴',
    '护肤品/洗护',
    'daily',
    '精华,水乳,面霜,洁面,洗发水,沐浴露 skincare,lotion',
  ),
  IconSpec(
    'perfume',
    '💐',
    '香水/美妆',
    'daily',
    '香氛,古龙水,口红,化妆品 perfume,fragrance,cosmetic',
  ),
  IconSpec('umbrella', '☂️', '雨伞', 'daily', '遮阳伞,晴雨伞,雨具 umbrella,rain'),
  IconSpec('candle', '🕯️', '香薰/蜡烛', 'daily', '香氛,扩香,氛围 candle,aroma'),
  IconSpec('book', '📖', '书籍/阅读', 'daily', '图书,阅读,小说,杂志,教材 book,reading'),
  IconSpec('pen', '🖊️', '钢笔/文具', 'daily', '签字笔,铅笔,画笔,文具,办公 pen,pencil'),
  IconSpec('scissors', '✂️', '剪刀/美工刀', 'daily', '裁纸,美工刀,尺子,文具 scissors,cutter'),
  IconSpec('broom', '🧹', '扫帚/清洁', 'daily', '拖把,打扫,卫生,洁具 broom,mop,clean'),
  IconSpec('tissue', '🧻', '纸巾/抽纸', 'daily', '卷纸,湿巾,日耗品,纸巾盒 tissue,paper'),
  IconSpec('clock', '⏰', '闹钟/日历', 'daily', '时钟,挂钟,日程,时间 clock,alarm,calendar'),
  IconSpec('luggage', '🧳', '行李箱', 'daily', '拉杆箱,登机箱,差旅,旅行 luggage,suitcase'),
  IconSpec('backpack', '🎒', '双肩包', 'daily', '背包,书包,电脑包,通勤包 backpack,bag'),
  IconSpec(
    'wallet',
    '👛',
    '钱包/卡包',
    'daily',
    '零钱包,银行卡,发票,证件,护照 wallet,card,passport',
  ),
  IconSpec(
    'package',
    '📦',
    '包裹/通用物品',
    'daily',
    '快递,盒子,礼盒,默认,箱子 package,box,parcel,gift',
  ),
  IconSpec('toolbox', '🧰', '工具箱', 'daily', '维修,五金,锤子,扳手,螺丝刀 toolbox,tools'),
  IconSpec(
    'laundry_detergent',
    '🧴',
    '洗衣液',
    'daily',
    '洗涤剂,柔顺剂,洗衣,清洁 detergent,laundry',
  ),
  IconSpec('mop', '🧹', '拖把', 'daily', '拖布,地板清洁,旋转拖把 mop'),
  IconSpec('towel', '🧺', '毛巾/浴巾', 'daily', '面巾,洗脸巾,浴巾 towel'),
  IconSpec('hair_brush', '🪮', '梳子', 'daily', '气垫梳,发梳,美发 hair brush,comb'),
  IconSpec(
    'makeup_lipstick',
    '💄',
    '口红/彩妆',
    'daily',
    '唇膏,化妆品,美妆 lipstick,makeup',
  ),
  IconSpec('notebook', '📓', '笔记本/手账', 'daily', '本子,记录,文具,日记 notebook,journal'),
  IconSpec('tape_measure', '📏', '卷尺', 'daily', '皮尺,测量,装修,工具 tape measure'),
  IconSpec(
    'electric_drill',
    '🔧',
    '电钻',
    'daily',
    '手电钻,冲击钻,装修,工具 drill,power tool',
  ),
  IconSpec('battery_pack', '🔋', '电池', 'daily', '干电池,充电电池,五号,七号,纽扣电池 battery'),
  IconSpec('gift_box', '🎁', '礼盒/礼物', 'daily', '礼物,伴手礼,包装,赠送 gift box,present'),
  IconSpec(
    'id_card',
    '💳',
    '证件/工牌',
    'daily',
    '身份证,门禁卡,工牌,护照,会员卡 id card,badge',
  ),
  IconSpec(
    'folder',
    '📁',
    '文件夹/票据',
    'daily',
    '档案袋,票据,收纳,凭证,保修卡 folder,document',
  ),
  IconSpec('electric_shaver', '🪒', '电动剃须刀', 'daily', '刮胡刀,剃须,个护 shaver,razor'),
  IconSpec(
    'beauty_device',
    '💆',
    '美容仪',
    'daily',
    '射频,导入仪,护肤仪器,家用美容 beauty device',
  ),
  IconSpec('water_flosser', '🪥', '冲牙器', 'daily', '水牙线,口腔清洁,洗牙 water flosser'),

  // ================= 健康 (health — 26) =================
  IconSpec(
    'medicine_pill',
    '💊',
    '药片/片剂',
    'health',
    '药品,片剂,药板,内服,冲剂 pill,tablet,medicine',
  ),
  IconSpec(
    'capsule',
    '💊',
    '胶囊/内服药',
    'health',
    '药品,胶囊,缓释胶囊,服药 capsule,pill,medicine',
  ),
  IconSpec(
    'medicine_bottle',
    '🧴',
    '药瓶/制剂',
    'health',
    '瓶装药,碘伏,消毒液,滴剂 medicine bottle,pharmacy',
  ),
  IconSpec(
    'eye_drops',
    '💧',
    '眼药水/滴眼液',
    'health',
    '滴眼液,滴耳液,人工泪液,眼科 eye drops,ophthalmic',
  ),
  IconSpec(
    'ointment',
    '🧴',
    '外用药膏',
    'health',
    '软膏,乳膏,涂抹,外用,皮肤药 ointment,cream,external',
  ),
  IconSpec(
    'inhaler',
    '💨',
    '吸入剂/喷雾',
    'health',
    '鼻喷雾,气雾剂,雾化,咽喉喷剂 inhaler,spray,inhaled',
  ),
  IconSpec(
    'syrup',
    '🧪',
    '口服液/糖浆',
    'health',
    '糖浆,混悬液,止咳水,口服液 syrup,oral liquid',
  ),
  IconSpec(
    'bandage',
    '🩹',
    '创可贴/贴膏',
    'health',
    '贴剂,膏药,纱布,外伤,包扎 bandage,plaster,gauze',
  ),
  IconSpec(
    'thermometer',
    '🌡️',
    '体温计',
    'health',
    '耳温枪,额温枪,发烧,体温 thermometer,fever',
  ),
  IconSpec(
    'first_aid',
    '🧰',
    '家庭药箱/急救',
    'health',
    '急救包,应急,药盒,医疗箱 first aid,medicine chest',
  ),
  IconSpec(
    'vitamin',
    '💊',
    '维生素/保健品',
    'health',
    '鱼油,钙片,益生菌,营养,补剂 vitamin,supplement',
  ),
  IconSpec(
    'syringe',
    '💉',
    '注射剂/针剂',
    'health',
    '胰岛素,注射,疫苗,检测试剂 syringe,injection',
  ),
  IconSpec('mask', '😷', '口罩/防护', 'health', 'n95,医用口罩,防护 mask,protection'),
  IconSpec(
    'massage_gun',
    '💆',
    '筋膜枪/按摩仪',
    'health',
    '放松,按摩器,颈椎仪,理疗 massage gun,relax',
  ),
  IconSpec('scale', '⚖️', '体脂秤/体重秤', 'health', '电子秤,健康监测,称重 scale,weight'),
  IconSpec(
    'dumbbell',
    '🏋️',
    '哑铃/健身',
    'health',
    '力量训练,瑜伽,运动器材,健身 dumbbell,fitness',
  ),
  IconSpec(
    'chinese_medicine',
    '🍵',
    '中成药/冲剂',
    'health',
    '中药,颗粒,冲剂,感冒灵,袋装,中成药 tcm,granule',
  ),
  IconSpec(
    'patch_plaster',
    '🩹',
    '膏药贴',
    'health',
    '贴剂,止痛贴,膏药,理疗,关节贴 patch,plaster',
  ),
  IconSpec('nasal_spray', '💧', '滴鼻/滴耳液', 'health', '鼻喷雾,滴耳液,鼻腔护理 nasal spray'),
  IconSpec(
    'blood_pressure',
    '🩺',
    '血压计',
    'health',
    '血压仪,测量,健康监测 blood pressure monitor',
  ),
  IconSpec('oximeter', '🩸', '血氧仪', 'health', '血氧,心率,指夹,血氧检测 oximeter'),
  IconSpec(
    'hot_water_bag',
    '♨️',
    '暖水袋',
    'health',
    '热水袋,暖手宝,取暖,暖宝宝 hot water bag',
  ),
  IconSpec('yoga_mat', '🧘', '瑜伽垫', 'health', '瑜伽,健身,运动垫 yoga mat'),
  IconSpec('jump_rope', '🤸', '跳绳', 'health', '健身,有氧,运动,燃脂 jump rope'),
  IconSpec('foam_roller', '🧴', '泡沫轴', 'health', '筋膜放松,恢复,按摩 foam roller'),
  IconSpec(
    'knee_brace',
    '🦵',
    '护膝/护具',
    'health',
    '护具,运动防护,护腕,护踝 knee brace,support',
  ),

  // ================= 服饰 (apparel — 20) =================
  IconSpec(
    'shirt',
    '👕',
    '衬衫/上衣',
    'apparel',
    't恤,短袖,衬衫,上衣,衣服 shirt,tshirt,top',
  ),
  IconSpec('dress', '👗', '连衣裙', 'apparel', '裙子,女装,衣服 dress,skirt'),
  IconSpec('jacket', '🧥', '夹克/风衣', 'apparel', '夹克,风衣,外套,冲锋衣 jacket,coat'),
  IconSpec('sneaker', '👟', '运动鞋', 'apparel', '跑鞋,球鞋,板鞋 sneaker,running shoe'),
  IconSpec('boots', '👢', '靴子', 'apparel', '马丁靴,皮靴,鞋子 boots,shoe'),
  IconSpec('glasses', '👓', '眼镜', 'apparel', '近视镜,防蓝光,框架眼镜 glasses,eyewear'),
  IconSpec(
    'handbag',
    '👜',
    '手提包',
    'apparel',
    '托特包,单肩包,包包,公文包 handbag,tote,bag',
  ),
  IconSpec('cap', '🧢', '帽子', 'apparel', '棒球帽,鸭舌帽,渔夫帽,防晒 cap,hat'),
  IconSpec('tshirt', '👕', 'T恤', 'apparel', '短袖,上衣,打底衫 t-shirt,tee,shirt'),
  IconSpec(
    'sweater',
    '🧶',
    '毛衣/卫衣',
    'apparel',
    '针织衫,毛衫,连帽卫衣,保暖 sweater,hoodie',
  ),
  IconSpec('trousers', '👖', '裤子', 'apparel', '长裤,牛仔裤,休闲裤,运动裤 trousers,pants'),
  IconSpec(
    'down_jacket',
    '🧥',
    '羽绒服',
    'apparel',
    '外套,大衣,保暖,冬季,棉服 down jacket,puffer',
  ),
  IconSpec(
    'dress_shoe',
    '👞',
    '皮鞋',
    'apparel',
    '正装鞋,牛津鞋,德比鞋,鞋子 dress shoe,oxford',
  ),
  IconSpec('slippers', '🩴', '拖鞋', 'apparel', '居家拖鞋,凉拖,棉拖 slippers'),
  IconSpec('belt', '🪢', '腰带', 'apparel', '皮带,腰带扣,皮革 belt'),
  IconSpec('scarf', '🧣', '围巾', 'apparel', '披肩,保暖,配饰 scarf'),
  IconSpec(
    'jewelry',
    '💍',
    '首饰/戒指',
    'apparel',
    '项链,戒指,珠宝,耳饰 jewelry,ring,necklace',
  ),
  IconSpec('sunglasses', '🕶️', '墨镜', 'apparel', '太阳镜,防紫外线,偏光 sunglasses'),
  IconSpec(
    'crossbody_bag',
    '👜',
    '斜挎包',
    'apparel',
    '单肩包,小包,通勤,手机包 crossbody bag',
  ),
  IconSpec(
    'classic_watch',
    '⌚',
    '机械表',
    'apparel',
    '手表,腕表,正装表,石英表 classic watch',
  ),

  // ================= 出行爱好 (hobby — 22) =================
  IconSpec(
    'bicycle',
    '🚲',
    '自行车',
    'hobby',
    '公路车,山地车,骑行,瑞豹 bike,bicycle,cycling',
  ),
  IconSpec('car', '🚗', '汽车', 'hobby', '轿车,新能源,代步,车载,通勤 car,auto,vehicle'),
  IconSpec('scooter', '🛵', '电动车/摩托', 'hobby', '电瓶车,踏板车,滑板车,摩托车 scooter,ebike'),
  IconSpec('guitar', '🎸', '吉他/乐器', 'hobby', '尤克里里,乐器,音乐 guitar,ukulele,music'),
  IconSpec(
    'badminton',
    '🏸',
    '羽毛球/球拍',
    'hobby',
    '羽毛球,网球,乒乓球,球拍 badminton,sports',
  ),
  IconSpec('tent', '⛺', '帐篷/露营', 'hobby', '户外,天幕,露营,登山 tent,camping,outdoor'),
  IconSpec('pet_food', '🐶', '宠物用品', 'hobby', '猫粮,狗粮,猫咪,狗狗,宠物用品 pet,dog,cat'),
  IconSpec(
    'motorcycle',
    '🏍️',
    '摩托车',
    'hobby',
    '机车,摩托,骑行,巡航 motorcycle,motorbike',
  ),
  IconSpec('skateboard', '🛹', '滑板', 'hobby', '长板,陆冲,街头,板类 skateboard'),
  IconSpec('helmet', '🪖', '头盔', 'hobby', '骑行头盔,安全帽,护具 helmet,gear'),
  IconSpec('stroller', '🍼', '婴儿车', 'hobby', '童车,推车,母婴,宝宝 stroller,baby'),
  IconSpec(
    'piano_keyboard',
    '🎹',
    '电钢琴',
    'hobby',
    '键盘琴,合成器,midi,数码钢琴 piano,keyboard',
  ),
  IconSpec('vinyl_record', '💿', '黑胶唱片', 'hobby', '唱片,黑胶,唱机,音乐 vinyl,record'),
  IconSpec(
    'board_game',
    '♟️',
    '桌游/棋类',
    'hobby',
    '棋盘,桌游,棋类,国际象棋 board game,chess',
  ),
  IconSpec(
    'figurine',
    '🧸',
    '手办/潮玩',
    'hobby',
    '公仔,摆件,收藏,潮玩 figurine,collectible',
  ),
  IconSpec(
    'lego_brick',
    '🧱',
    '积木/模型',
    'hobby',
    '乐高,拼装,模型,积木 lego,brick,model',
  ),
  IconSpec('fishing_rod', '🎣', '钓竿', 'hobby', '钓鱼,垂钓,户外,渔具 fishing rod'),
  IconSpec('basketball', '🏀', '篮球', 'hobby', '球类,运动,球场 basketball'),
  IconSpec('tennis_racket', '🎾', '网球拍', 'hobby', '球拍,网球,运动 tennis racket'),
  IconSpec('camping_chair', '🏕️', '露营椅', 'hobby', '折叠椅,户外,露营 camping chair'),
  IconSpec('pet_bed', '🐾', '宠物窝', 'hobby', '猫窝,狗窝,宠物用品,宠物床 pet bed'),
  IconSpec(
    'controller',
    '🎮',
    '游戏手柄',
    'hobby',
    '手柄,ps5,xbox,控制器 controller,gamepad',
  ),
];

const _assetPrefix = 'asset:';
const _fluentPrefix = 'fluent:';

final _validSlugs = <String>{for (final spec in itemIconSpecs) spec.slug};

final _categoryBySlug = <String, String>{
  for (final spec in itemIconSpecs) spec.slug: spec.category,
};

final _glyphBySlug = <String, String>{
  for (final spec in itemIconSpecs) spec.slug: spec.glyph,
};

/// Full backward-compatibility map covering all 206 legacy `fluent:<slug>`
/// values, previous IconPark slugs, and common AI aliases -> our 199-icon
/// matte 3D catalog slugs so no existing record or backup ever breaks.
const _legacySlugAlias = <String, String>{
  // Digital & peripherals
  'laptop': 'laptop',
  'desktop_computer': 'desktop_tower',
  'monitor': 'monitor',
  'tablet': 'tablet',
  'ipad': 'tablet',
  'mobile_phone': 'smartphone',
  'smartphone': 'smartphone',
  'pager': 'smartphone',
  'telephone': 'smartphone',
  'telephone_receiver': 'smartphone',
  'tws_earbuds': 'tws_earbuds',
  'earbuds': 'tws_earbuds',
  'airpods': 'tws_earbuds',
  'headphone': 'headphones',
  'headphones': 'headphones',
  'smart_speaker': 'smart_speaker',
  'speaker': 'smart_speaker',
  'speaker_high_volume': 'smart_speaker',
  'router': 'router',
  'satellite_antenna': 'router',
  'mini_pc_nas': 'mini_pc_nas',
  'mini_pc': 'mini_pc_nas',
  'nas': 'mini_pc_nas',
  'desktop_tower': 'desktop_tower',
  'computer': 'desktop_tower',
  'keyboard': 'keyboard',
  'computer_mouse': 'mouse',
  'mouse': 'mouse',
  'printer': 'printer',
  'camera': 'camera',
  'lens': 'camera_lens',
  'camera_lens': 'camera_lens',
  'video_camera': 'camera',
  'drone': 'drone',
  'projector': 'projector',
  'television': 'tv',
  'tv': 'tv',
  'watch': 'smartwatch',
  'smartwatch': 'smartwatch',
  'classic_watch': 'classic_watch',
  'handheld_console': 'game_console',
  'game_console': 'game_console',
  'video_game': 'game_console',
  'joystick': 'controller',
  'controller': 'controller',
  'game_handle': 'controller',
  'power_bank': 'power_bank',
  'battery': 'battery_pack',
  'battery_pack': 'battery_pack',
  'electric_plug': 'power_strip',
  'plug': 'power_strip',
  'power_strip': 'power_strip',
  'usb_drive': 'usb_hub',
  'usb_hub': 'usb_hub',
  'ssd': 'ssd_drive',
  'ssd_drive': 'ssd_drive',
  'optical_disk': 'ssd_drive',
  'floppy_disk': 'ssd_drive',
  'charger_gan': 'charger_gan',
  'charger': 'charger_gan',
  'e_reader': 'e_reader',
  'kindle': 'e_reader',
  'stylus_pen': 'stylus_pen',
  'stylus': 'stylus_pen',
  'tripod': 'tripod',
  'microphone': 'microphone',
  'mic': 'microphone',
  'vr_headset': 'vr_headset',
  'vr': 'vr_headset',
  'desk_lamp': 'lamp',
  'light_bulb': 'lamp',
  'flashlight': 'lamp',

  // Appliances
  'fridge': 'fridge',
  'refrigerator': 'fridge',
  'washer': 'washer',
  'washing_machine': 'washer',
  'air_conditioner': 'air_conditioner',
  'air_purifier': 'air_purifier',
  'robot_vacuum': 'robot_vacuum',
  'vacuum_cleaner': 'robot_vacuum',
  'vacuum_stick': 'vacuum_stick',
  'stick_vacuum': 'vacuum_stick',
  'hair_dryer': 'hair_dryer',
  'rice_cooker': 'rice_cooker',
  'coffee_maker': 'coffee_maker',
  'microwave': 'microwave',
  'oven': 'oven',
  'toaster': 'toaster',
  'bread_maker': 'toaster',
  'air_fryer': 'air_fryer',
  'induction_cooker': 'induction_cooker',
  'blender': 'blender',
  'juicer': 'blender',
  'water_purifier': 'water_purifier',
  'electric_kettle': 'electric_kettle',
  'kettle': 'electric_kettle',
  'electric_fan': 'fan',
  'folding_hand_fan': 'fan',
  'fan': 'fan',
  'dishwasher': 'dishwasher',
  'humidifier': 'humidifier',
  'dehumidifier': 'dehumidifier',
  'heater': 'heater',
  'garment_steamer': 'garment_steamer',
  'steamer': 'garment_steamer',
  'electric_iron': 'garment_steamer',
  'iron': 'garment_steamer',
  'range_hood': 'range_hood',
  'water_heater': 'water_heater',
  'clothes_dryer': 'clothes_dryer',
  'dryer': 'clothes_dryer',

  // Home & spaces
  'house': 'house',
  'office_building': 'office_building',
  'office': 'office_building',
  'desk': 'desk',
  'table': 'desk',
  'dining_table': 'dining_table',
  'coffee_table': 'coffee_table',
  'chair': 'chair',
  'stool': 'stool',
  'couch': 'sofa',
  'couch_and_lamp': 'sofa',
  'sofa': 'sofa',
  'bed': 'bed',
  'wardrobe': 'wardrobe',
  'bookshelf': 'bookshelf',
  'file_cabinet': 'file_cabinet',
  'bedside_table': 'nightstand',
  'nightstand': 'nightstand',
  'cabinet': 'file_cabinet',
  'shoe_rack': 'shoe_rack',
  'storage_box': 'storage_box',
  'storage_basket': 'storage_basket',
  'basket': 'storage_basket',
  'lamp': 'lamp',
  'plant': 'plant',
  'potted_plant': 'plant',
  'cactus': 'plant',
  'seedling': 'plant',
  'curtain': 'curtain',
  'window': 'curtain',
  'door': 'wardrobe',
  'mirror': 'mirror',
  'pillow': 'pillow',
  'blanket': 'blanket',
  'rug': 'rug',
  'carpet': 'rug',
  'painting_frame': 'painting_frame',
  'framed_picture': 'painting_frame',
  'trash_can': 'trash_can',
  'wastebasket': 'trash_can',
  'clothes_hanger': 'clothes_hanger',
  'hanger': 'clothes_hanger',
  'smart_thermostat': 'smart_thermostat',
  'thermostat': 'smart_thermostat',
  'hygrometer': 'smart_thermostat',
  'safe_box': 'safe_box',
  'safe': 'safe_box',
  'smart_lock': 'smart_lock',
  'security_camera': 'security_camera',
  'candle': 'candle',
  'alarm_clock': 'clock',
  'mantelpiece_clock': 'clock',
  'clock': 'clock',
  'bathtub': 'skincare',
  'shower': 'water_heater',
  'toilet': 'tissue',
  'soap': 'skincare',
  'hand_wash': 'skincare',
  'toothbrush': 'electric_toothbrush',
  'electric_toothbrush': 'electric_toothbrush',
  'roll_of_paper': 'tissue',
  'tissue': 'tissue',
  'broom': 'broom',
  'bucket': 'broom',
  'mop': 'mop',
  'towel': 'towel',
  'ladder': 'toolbox',
  'toolbox': 'toolbox',
  'umbrella': 'umbrella',
  'locked': 'key',
  'key': 'key',
  'bell': 'clock',
  'round_pushpin': 'pin',
  'pin': 'pin',

  // Kitchen & tableware
  'teapot': 'tea_set',
  'teacup': 'coffee_cup',
  'teacup_without_handle': 'coffee_cup',
  'hot_beverage': 'coffee_cup',
  'coffee_cup': 'coffee_cup',
  'thermos': 'thermos',
  'cooking_pot': 'soup_pot',
  'pot_of_food': 'soup_pot',
  'frying_pan': 'frying_pan',
  'cooking': 'frying_pan',
  'kitchen_knife': 'knife_block',
  'chopping_board': 'knife_block',
  'bowl': 'bowl_chopsticks',
  'bowl_with_spoon': 'bowl_chopsticks',
  'chopsticks': 'bowl_chopsticks',
  'fork_and_knife': 'bowl_chopsticks',
  'spoon': 'bowl_chopsticks',
  'wine_glass': 'wine_glass',
  'beer_mug': 'wine_glass',
  'cocktail_glass': 'wine_glass',
  'bottle': 'thermos',
  'bottle_with_popping_cork': 'wine_glass',
  'honey_pot': 'spice_jar',
  'spice_jar': 'spice_jar',
  'tea_set': 'tea_set',
  'lunch_box': 'lunch_box',
  'baking_set': 'baking_set',
  'kitchen_utensils': 'kitchen_utensils',
  'bread': 'toaster',
  'cheese_wedge': 'coffee_cup',
  'red_apple': 'coffee_cup',
  'banana': 'coffee_cup',
  'carrot': 'coffee_cup',
  'broccoli': 'coffee_cup',
  'takeout_box': 'lunch_box',
  'salt': 'spice_jar',
  'rice_ball': 'rice_cooker',

  // Apparel
  't_shirt': 'tshirt',
  'tshirt': 'tshirt',
  'shirt': 'shirt',
  'sweater': 'sweater',
  'hoodie': 'sweater',
  'womans_clothes': 'shirt',
  'coat': 'down_jacket',
  'down_jacket': 'down_jacket',
  'jacket': 'jacket',
  'jeans': 'trousers',
  'trousers': 'trousers',
  'dress': 'dress',
  'scarf': 'scarf',
  'gloves': 'cap',
  'cap': 'cap',
  'billed_cap': 'cap',
  'hat': 'cap',
  'top_hat': 'cap',
  'womans_hat': 'cap',
  'running_shoe': 'sneaker',
  'sneaker': 'sneaker',
  'boots': 'boots',
  'womans_boot': 'boots',
  'high_heels': 'dress_shoe',
  'high_heeled_shoe': 'dress_shoe',
  'dress_shoe': 'dress_shoe',
  'slippers': 'slippers',
  'belt': 'belt',
  'handbag': 'handbag',
  'shopping_bag': 'handbag',
  'shopping_bags': 'handbag',
  'crossbody_bag': 'crossbody_bag',
  'briefcase': 'handbag',
  'backpack': 'backpack',
  'wallet': 'wallet',
  'purse': 'wallet',
  'glasses': 'glasses',
  'sunglasses': 'sunglasses',
  'ring': 'jewelry',
  'jewelry': 'jewelry',
  'gem_stone': 'jewelry',
  'crown': 'jewelry',

  // Travel & sports
  'automobile': 'car',
  'taxi': 'car',
  'car': 'car',
  'bus': 'car',
  'train': 'car',
  'bullet_train': 'car',
  'airplane': 'luggage',
  'ship': 'luggage',
  'sailboat': 'luggage',
  'fuel_pump': 'car',
  'anchor': 'luggage',
  'bicycle': 'bicycle',
  'motor_scooter': 'scooter',
  'motorcycle': 'motorcycle',
  'scooter': 'scooter',
  'skateboard': 'skateboard',
  'helmet': 'helmet',
  'stroller': 'stroller',
  'luggage': 'luggage',
  'passport': 'id_card',
  'compass': 'tent',
  'world_map': 'luggage',
  'ticket': 'wallet',
  'tent': 'tent',
  'camping': 'camping_chair',
  'camping_chair': 'camping_chair',
  'dumbbell': 'dumbbell',
  'fitness': 'dumbbell',
  'yoga_mat': 'yoga_mat',
  'jump_rope': 'jump_rope',
  'foam_roller': 'foam_roller',
  'knee_brace': 'knee_brace',
  'soccer_ball': 'badminton',
  'basketball': 'basketball',
  'baseball': 'badminton',
  'tennis': 'tennis_racket',
  'tennis_racket': 'tennis_racket',
  'volleyball': 'badminton',
  'american_football': 'badminton',
  'bowling': 'badminton',
  'ping_pong': 'badminton',
  'badminton': 'badminton',
  'bullseye': 'badminton',
  'fishing_pole': 'fishing_rod',
  'fishing_rod': 'fishing_rod',
  'skis': 'tent',
  'ice_skate': 'sneaker',
  'kite': 'tent',
  'swimming': 'badminton',
  'pet_food': 'pet_food',
  'pet_bed': 'pet_bed',

  // Media, hobby & tools
  'books': 'bookshelf',
  'open_book': 'book',
  'book': 'book',
  'notebook': 'notebook',
  'ledger': 'folder',
  'newspaper': 'book',
  'bookmark_tabs': 'book',
  'pencil': 'pen',
  'pen': 'pen',
  'paintbrush': 'pen',
  'artist_palette': 'pen',
  'guitar': 'guitar',
  'violin': 'guitar',
  'drum': 'guitar',
  'trumpet': 'guitar',
  'saxophone': 'guitar',
  'musical_notes': 'vinyl_record',
  'musical_keyboard': 'piano_keyboard',
  'piano': 'piano_keyboard',
  'piano_keyboard': 'piano_keyboard',
  'movie_camera': 'camera',
  'film_frames': 'vinyl_record',
  'chess': 'board_game',
  'chess_pawn': 'board_game',
  'board_game': 'board_game',
  'puzzle_piece': 'lego_brick',
  'lego_brick': 'lego_brick',
  'game_die': 'board_game',
  'figurine': 'figurine',
  'performing_arts': 'figurine',
  'clapper_board': 'camera',
  'package': 'package',
  'hammer': 'toolbox',
  'hammer_and_wrench': 'toolbox',
  'wrench': 'toolbox',
  'screwdriver': 'toolbox',
  'electric_drill': 'electric_drill',
  'drill': 'electric_drill',
  'gear': 'toolbox',
  'nut_and_bolt': 'toolbox',
  'carpentry_saw': 'toolbox',
  'axe': 'toolbox',
  'magnet': 'toolbox',
  'ruler': 'scissors',
  'straight_ruler': 'scissors',
  'triangular_ruler': 'scissors',
  'tape_measure': 'tape_measure',
  'scissors': 'scissors',
  'pushpin': 'pin',
  'paperclip': 'pen',
  'file_folder': 'folder',
  'folder': 'folder',
  'card_file_box': 'file_cabinet',
  'gift_box': 'gift_box',
  'wrapped_gift': 'gift_box',
  'gift': 'gift_box',
  'id_card': 'id_card',
  'badge': 'id_card',
  'shopping_cart': 'storage_basket',
  'money_bag': 'wallet',
  'coin': 'wallet',
  'credit_card': 'wallet',
  'receipt': 'folder',
  'calendar': 'clock',
  'notepad': 'notebook',
  'spiral_notepad': 'notebook',
  'e_mail': 'folder',
  'globe_with_meridians': 'luggage',
  'teddy_bear': 'figurine',
  'dog': 'pet_food',
  'dog_face': 'pet_food',
  'cat': 'pet_food',
  'cat_face': 'pet_food',
  'baby_stroller': 'stroller',
  'abacus': 'notebook',
  'rocket': 'lego_brick',

  // Health & personal care
  'pill': 'medicine_pill',
  'medicine': 'medicine_pill',
  'medicine_pill': 'medicine_pill',
  'medicine_tablet': 'medicine_pill',
  'capsule': 'capsule',
  'medicine_bottle': 'medicine_bottle',
  'eye_drops': 'eye_drops',
  'ointment': 'ointment',
  'cream': 'ointment',
  'inhaler': 'inhaler',
  'spray': 'inhaler',
  'nasal_spray': 'nasal_spray',
  'syrup': 'syrup',
  'traditional_medicine': 'chinese_medicine',
  'chinese_medicine': 'chinese_medicine',
  'granule': 'chinese_medicine',
  'bandage': 'bandage',
  'adhesive_bandage': 'bandage',
  'patch_plaster': 'patch_plaster',
  'plaster': 'patch_plaster',
  'thermometer': 'thermometer',
  'blood_pressure': 'blood_pressure',
  'oximeter': 'oximeter',
  'hot_water_bag': 'hot_water_bag',
  'first_aid': 'first_aid',
  'first_aid_kit': 'first_aid',
  'medicine_chest': 'first_aid',
  'ambulance': 'first_aid',
  'vitamin': 'vitamin',
  'supplement': 'vitamin',
  'syringe': 'syringe',
  'mask': 'mask',
  'face_mask': 'mask',
  'massage_gun': 'massage_gun',
  'scale': 'scale',
  'stethoscope': 'blood_pressure',
  'test_tube': 'syrup',
  'microscope': 'first_aid',
  'dna': 'vitamin',
  'drop_of_blood': 'oximeter',
  'anatomical_heart': 'blood_pressure',
  'lungs': 'inhaler',
  'tooth': 'electric_toothbrush',
  'tooth_care': 'electric_toothbrush',
  'skincare': 'skincare',
  'facial_cleanser': 'skincare',
  'hand_cream': 'skincare',
  'perfume': 'perfume',
  'lipstick': 'makeup_lipstick',
  'makeup_lipstick': 'makeup_lipstick',
  'comb': 'hair_brush',
  'hair_brush': 'hair_brush',
  'razor': 'electric_shaver',
  'electric_shaver': 'electric_shaver',
  'beauty_device': 'beauty_device',
  'water_flosser': 'water_flosser',
  'laundry_detergent': 'laundry_detergent',
};

/// Comprehensive legacy Unicode emoji map (keys stored WITHOUT variation
/// selector U+FE0F so both `🗄️` and `🗄` match identically).
const _legacyEmoji = <String, String>{
  // Digital
  '💻': 'laptop',
  '🖥': 'monitor',
  '⌨': 'keyboard',
  '🖱': 'mouse',
  '🖨': 'printer',
  '📱': 'smartphone',
  '📟': 'smartphone',
  '☎': 'smartphone',
  '📞': 'smartphone',
  '📡': 'router',
  '🔋': 'battery_pack',
  '🔌': 'power_strip',
  '💡': 'lamp',
  '🔦': 'lamp',
  '📺': 'tv',
  '💿': 'vinyl_record',
  '💾': 'ssd_drive',
  '🎧': 'headphones',
  '🔊': 'smart_speaker',
  '📷': 'camera',
  '📸': 'camera',
  '📹': 'security_camera',
  '📽': 'projector',
  '🕹': 'controller',
  '⌚': 'smartwatch',
  '🛸': 'drone',
  '🥽': 'vr_headset',
  '🎤': 'microphone',

  // Appliances & Home (including 🗄️ / 🗄 found on "桌子" in Spaces!)
  '🗄': 'file_cabinet',
  '🏠': 'house',
  '🏡': 'house',
  '🏢': 'office_building',
  '🏬': 'office_building',
  '🪑': 'chair',
  '🛋': 'sofa',
  '🛏': 'bed',
  '🚪': 'wardrobe',
  '🪟': 'curtain',
  '🛁': 'skincare',
  '🚿': 'water_heater',
  '🚽': 'tissue',
  '🪞': 'mirror',
  '🕯': 'candle',
  '⏰': 'clock',
  '🕰': 'clock',
  '🪴': 'plant',
  '🌵': 'plant',
  '🧹': 'broom',
  '🪣': 'mop',
  '🧼': 'skincare',
  '🫧': 'skincare',
  '🪥': 'electric_toothbrush',
  '🧻': 'tissue',
  '🧺': 'storage_basket',
  '🪜': 'toolbox',
  '🪭': 'fan',
  '🌀': 'fan',
  '☂': 'umbrella',
  '☔': 'umbrella',
  '🔒': 'smart_lock',
  '🔑': 'key',
  '🖼': 'painting_frame',
  '🗑': 'trash_can',
  '🔔': 'clock',
  '🧊': 'fridge',
  '❄': 'air_conditioner',
  '🌬': 'air_purifier',
  '🤖': 'robot_vacuum',
  '💨': 'hair_dryer',
  '🍚': 'rice_cooker',
  '♨': 'microwave',
  '🔥': 'oven',
  '🌫': 'dehumidifier',
  '🔐': 'safe_box',

  // Kitchen
  '🫖': 'tea_set',
  '🍵': 'chinese_medicine',
  '☕': 'coffee_cup',
  '🥤': 'thermos',
  '🍴': 'kitchen_utensils',
  '🍽': 'dining_table',
  '🥄': 'kitchen_utensils',
  '🥣': 'bowl_chopsticks',
  '🔪': 'knife_block',
  '🍳': 'frying_pan',
  '🍲': 'soup_pot',
  '🍞': 'toaster',
  '🧀': 'spice_jar',
  '🍎': 'coffee_cup',
  '🍌': 'coffee_cup',
  '🥕': 'spice_jar',
  '🥦': 'spice_jar',
  '🍷': 'wine_glass',
  '🍺': 'wine_glass',
  '🍸': 'wine_glass',
  '🍾': 'wine_glass',
  '🥢': 'bowl_chopsticks',
  '🥡': 'lunch_box',
  '🍯': 'spice_jar',
  '🧂': 'spice_jar',
  '🍙': 'rice_cooker',
  '🍱': 'lunch_box',
  '🥐': 'baking_set',
  '🍟': 'air_fryer',

  // Apparel
  '👕': 'tshirt',
  '🧶': 'sweater',
  '👖': 'trousers',
  '👗': 'dress',
  '🧥': 'down_jacket',
  '👔': 'garment_steamer',
  '🧣': 'scarf',
  '🧤': 'cap',
  '🧢': 'cap',
  '🎩': 'cap',
  '👟': 'sneaker',
  '👞': 'dress_shoe',
  '👢': 'boots',
  '👠': 'dress_shoe',
  '🩴': 'slippers',
  '👒': 'cap',
  '👜': 'handbag',
  '👛': 'wallet',
  '🎒': 'backpack',
  '💼': 'handbag',
  '🛍': 'handbag',
  '👓': 'glasses',
  '🕶': 'sunglasses',
  '💍': 'jewelry',
  '💎': 'jewelry',
  '👑': 'jewelry',
  '👚': 'shirt',
  '🪢': 'belt',

  // Travel & hobby
  '🚗': 'car',
  '🚕': 'car',
  '🚌': 'car',
  '🚆': 'car',
  '🚅': 'car',
  '✈': 'luggage',
  '🚲': 'bicycle',
  '🛵': 'scooter',
  '🏍': 'motorcycle',
  '🛹': 'skateboard',
  '🚢': 'luggage',
  '⛵': 'luggage',
  '⛽': 'car',
  '🧳': 'luggage',
  '🛂': 'id_card',
  '🧭': 'tent',
  '🗺': 'luggage',
  '🎫': 'wallet',
  '⚓': 'luggage',
  '🍼': 'stroller',
  '🪖': 'helmet',
  '🐾': 'pet_bed',

  // Sports
  '🏋': 'dumbbell',
  '🏃': 'dumbbell',
  '⚽': 'badminton',
  '🏀': 'basketball',
  '⚾': 'badminton',
  '🎾': 'tennis_racket',
  '🏐': 'badminton',
  '🏈': 'badminton',
  '🎳': 'badminton',
  '🏓': 'badminton',
  '🏸': 'badminton',
  '🎯': 'badminton',
  '🤸': 'jump_rope',
  '🧘': 'yoga_mat',
  '🎣': 'fishing_rod',
  '🏕': 'camping_chair',
  '⛺': 'tent',
  '🎿': 'tent',
  '⛸': 'sneaker',
  '🪁': 'tent',
  '🏊': 'badminton',
  '🌱': 'plant',
  '🦵': 'knee_brace',

  // Media
  '📚': 'bookshelf',
  '📖': 'e_reader',
  '📓': 'notebook',
  '📒': 'folder',
  '📰': 'book',
  '📑': 'folder',
  '✏': 'pen',
  '🖊': 'pen',
  '🖌': 'pen',
  '🎨': 'pen',
  '🎸': 'guitar',
  '🎻': 'guitar',
  '🥁': 'guitar',
  '🎺': 'guitar',
  '🎷': 'guitar',
  '🎶': 'vinyl_record',
  '🎹': 'piano_keyboard',
  '🎥': 'camera',
  '🎞': 'vinyl_record',
  '🎮': 'controller',
  '♟': 'board_game',
  '🧩': 'lego_brick',
  '🎲': 'board_game',
  '🎭': 'figurine',
  '🎬': 'camera',
  '🧸': 'figurine',
  '🧱': 'lego_brick',

  // Tools
  '🔨': 'toolbox',
  '🛠': 'toolbox',
  '🧰': 'toolbox',
  '🪛': 'toolbox',
  '🔩': 'toolbox',
  '⚙': 'toolbox',
  '🔧': 'toolbox',
  '🪚': 'toolbox',
  '🪓': 'toolbox',
  '🧲': 'toolbox',
  '📏': 'tape_measure',
  '📐': 'tape_measure',
  '✂': 'scissors',
  '📌': 'pin',
  '📎': 'pen',
  '📦': 'package',
  '🗃': 'file_cabinet',
  '📁': 'folder',
  '🪵': 'desk',

  // Health & Personal Care
  '💊': 'medicine_pill',
  '💉': 'syringe',
  '🩹': 'patch_plaster',
  '🩺': 'blood_pressure',
  '🌡': 'thermometer',
  '🧪': 'syrup',
  '🔬': 'first_aid',
  '🧬': 'vitamin',
  '🩸': 'oximeter',
  '🫀': 'blood_pressure',
  '🫁': 'inhaler',
  '🦷': 'electric_toothbrush',
  '🚑': 'first_aid',
  '🏥': 'first_aid',
  '🧴': 'skincare',
  '💐': 'perfume',
  '💄': 'makeup_lipstick',
  '💆': 'massage_gun',
  '🪒': 'electric_shaver',
  '🪮': 'hair_brush',
  '😷': 'mask',
  '💧': 'eye_drops',
  '⚖': 'scale',

  // Misc
  '📍': 'pin',
  '🎁': 'gift_box',
  '🛒': 'storage_basket',
  '💰': 'wallet',
  '🪙': 'wallet',
  '💳': 'id_card',
  '🧾': 'folder',
  '📅': 'clock',
  '🗒': 'notebook',
  '📧': 'folder',
  '🌐': 'luggage',
  '🐶': 'pet_food',
  '🐱': 'pet_food',
  '🧮': 'notebook',
  '🚀': 'lego_brick',
};

String _stripVariationSelectors(String value) =>
    value.replaceAll('\uFE0F', '').replaceAll('\uFE0E', '').trim();

String _canonicalizeSlug(String rawSlug) {
  final slug = rawSlug.trim().toLowerCase();
  if (_validSlugs.contains(slug)) return slug;
  final mapped = _legacySlugAlias[slug];
  if (mapped != null && _validSlugs.contains(mapped)) return mapped;
  return 'package';
}

/// Returns the canonical persisted icon value (`asset:<slug>`).
String itemIconValue(String slug) => '$_assetPrefix${_canonicalizeSlug(slug)}';

/// Resolves any persisted icon value across all 3 backward-compatible layers:
/// 1. `asset:<slug>` (canonical unified 3D format)
/// 2. `fluent:<slug>` (v1.3.9 legacy 3D catalog, all 206 aliases mapped)
/// 3. Raw Unicode emoji (including variation-selector-stripped forms such as
///    `🗄️` -> `file_cabinet`, `💊` -> `medicine_pill`, `📦` -> `package`)
///
/// Empty strings gracefully resolve to `package` so no item or space ever
/// renders blank. Returns `null` only for genuinely unmapped custom text.
String? itemIconSlug(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'package';

  // Layer 1: canonical `asset:<slug>`
  if (trimmed.startsWith(_assetPrefix)) {
    final slug = trimmed.substring(_assetPrefix.length);
    return slug.isEmpty ? 'package' : _canonicalizeSlug(slug);
  }

  // Layer 2: legacy `fluent:<slug>`
  if (trimmed.startsWith(_fluentPrefix)) {
    final slug = trimmed.substring(_fluentPrefix.length);
    return slug.isEmpty ? 'package' : _canonicalizeSlug(slug);
  }

  // Layer 3: legacy Unicode emoji (with or without variation selector U+FE0F)
  final normalized = _stripVariationSelectors(trimmed);
  final emojiSlug = _legacyEmoji[normalized] ?? _legacyEmoji[trimmed];
  if (emojiSlug != null) return emojiSlug;

  // Bare slug tolerance (e.g., from AI JSON output or migration scripts)
  final lower = trimmed.toLowerCase();
  if (_validSlugs.contains(lower)) return lower;
  final alias = _legacySlugAlias[lower];
  if (alias != null && _validSlugs.contains(alias)) return alias;

  return null;
}

/// Asset path for the bundled offline matte isometric 3D WebP icon.
String itemIconAsset(String slug) =>
    'assets/icons_3d/${_canonicalizeSlug(slug)}.webp';

/// Category key (`digital`, `appliance`, `home`, `kitchen`, `daily`, `health`,
/// `apparel`, `hobby`) for a slug.
String itemIconCategory(String slug) =>
    _categoryBySlug[_canonicalizeSlug(slug)] ?? 'daily';

/// Plain-text icon for places that cannot draw an image asset, such as the
/// printed storage sticker and share text.
String itemIconGlyph(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '📦';
  if (trimmed.startsWith(_assetPrefix) || trimmed.startsWith(_fluentPrefix)) {
    final slug = itemIconSlug(trimmed);
    if (slug == null) return '📦';
    return _glyphBySlug[slug] ?? '📦';
  }
  return trimmed;
}

/// Maps a medicine dosage type (and optional Chinese name/unit cues) to the
/// best matching canonical `asset:<slug>` 3D icon value.
String medicineTypeIconValue(
  String medicineType, {
  String unit = '',
  String name = '',
}) {
  final lowerName = name.toLowerCase();
  if (medicineType == 'ophthalmic' ||
      lowerName.contains('眼药') ||
      lowerName.contains('滴眼') ||
      lowerName.contains('泪液')) {
    return itemIconValue('eye_drops');
  }
  if (lowerName.contains('滴鼻') ||
      lowerName.contains('滴耳') ||
      lowerName.contains('鼻腔')) {
    return itemIconValue('nasal_spray');
  }
  if (medicineType == 'inhaled' ||
      lowerName.contains('喷雾') ||
      lowerName.contains('喷剂') ||
      lowerName.contains('吸入') ||
      lowerName.contains('气雾')) {
    return itemIconValue('inhaler');
  }
  if (medicineType == 'injection' ||
      lowerName.contains('注射') ||
      lowerName.contains('胰岛素') ||
      lowerName.contains('针剂')) {
    return itemIconValue('syringe');
  }
  if (medicineType == 'emergency' || lowerName.contains('急救')) {
    return itemIconValue('first_aid');
  }
  if (medicineType == 'external') {
    if (lowerName.contains('贴') ||
        lowerName.contains('膏药') ||
        lowerName.contains('创可贴') ||
        lowerName.contains('纱布') ||
        lowerName.contains('理疗')) {
      return itemIconValue('patch_plaster');
    }
    if (lowerName.contains('液') ||
        lowerName.contains('碘伏') ||
        lowerName.contains('酒精') ||
        unit == '瓶' ||
        unit == '毫升') {
      return itemIconValue('medicine_bottle');
    }
    return itemIconValue('ointment');
  }
  // Internal / oral dosage forms
  if (lowerName.contains('维生素') ||
      lowerName.contains('钙') ||
      lowerName.contains('鱼油') ||
      lowerName.contains('益生菌') ||
      lowerName.contains('保健')) {
    return itemIconValue('vitamin');
  }
  if (lowerName.contains('冲剂') ||
      lowerName.contains('颗粒') ||
      lowerName.contains('中药') ||
      lowerName.contains('丸') ||
      unit == '袋') {
    return itemIconValue('chinese_medicine');
  }
  if (lowerName.contains('口服液') ||
      lowerName.contains('糖浆') ||
      lowerName.contains('混悬液') ||
      unit == '毫升') {
    return itemIconValue('syrup');
  }
  if (unit == '瓶') {
    return itemIconValue('medicine_bottle');
  }
  if (lowerName.contains('胶囊') || unit == '粒') {
    return itemIconValue('capsule');
  }
  return itemIconValue('medicine_pill');
}

/// Validates an AI-suggested icon slug or infers the best canonical
/// `asset:<slug>` from item name, category, and medicine type.
String suggestItemIconValue({
  String? aiSlug,
  String name = '',
  String category = '',
  bool isMedicine = false,
  String medicineType = 'internal',
  String unit = '',
}) {
  if (aiSlug != null && aiSlug.trim().isNotEmpty) {
    final resolved = itemIconSlug(aiSlug.trim());
    if (resolved != null && _validSlugs.contains(resolved)) {
      return itemIconValue(resolved);
    }
  }
  if (isMedicine) {
    return medicineTypeIconValue(medicineType, unit: unit, name: name);
  }
  final n = name.trim().toLowerCase();
  if (n.isNotEmpty) {
    const keywordRules = <(List<String>, String)>[
      (['ipad', '平板', 'matepad', 'tablet'], 'tablet'),
      (['macbook', '笔记本', 'thinkpad', 'laptop'], 'laptop'),
      (['iphone', '手机', '小米1', '华为p', '华为mate', 'vivo', 'oppo'], 'smartphone'),
      (
        ['airpods', 'freeclip', 'freebuds', '无线耳机', '蓝牙耳机', 'earbuds'],
        'tws_earbuds',
      ),
      (['耳机', 'headphone'], 'headphones'),
      (['天猫精灵', '小爱', '小度', 'homepod', '智能音箱', '音箱'], 'smart_speaker'),
      (['路由器', 'router', '光猫', 'wifi'], 'router'),
      (['nas', '小主机', 'mac mini', '服务器', '软路由'], 'mini_pc_nas'),
      (['显示器', 'monitor', '屏幕'], 'monitor'),
      (['键盘', 'keyboard'], 'keyboard'),
      (['鼠标', 'mouse'], 'mouse'),
      (['手表', 'watch', '手环'], 'smartwatch'),
      (['相机', '微单', '单反', 'camera'], 'camera'),
      (['镜头', 'lens'], 'camera_lens'),
      (['无人机', '大疆', 'drone'], 'drone'),
      (['投影', 'projector'], 'projector'),
      (['switch', '掌机', '游戏机', 'steam deck'], 'game_console'),
      (['手柄', 'gamepad'], 'controller'),
      (['充电宝', '移动电源', 'power bank'], 'power_bank'),
      (['硬盘', 'ssd', '移动固态', 'u盘', '优盘'], 'ssd_drive'),
      (['扩展坞', 'hub', '转接'], 'usb_hub'),
      (['充电头', '氮化镓', 'gan', '充电器'], 'charger_gan'),
      (['插线板', '排插', '插座'], 'power_strip'),
      (['打印机', 'printer'], 'printer'),
      (['kindle', '电纸书', '阅读器'], 'e_reader'),
      (['手写笔', '触控笔', 'pencil'], 'stylus_pen'),
      (['三脚架', 'tripod'], 'tripod'),
      (['麦克风', '话筒', 'mic'], 'microphone'),
      (['vr', '头显'], 'vr_headset'),
      (['冰箱', '冰柜'], 'fridge'),
      (['洗衣机'], 'washer'),
      (['烘干机', '干衣机'], 'clothes_dryer'),
      (['空调'], 'air_conditioner'),
      (['净化器'], 'air_purifier'),
      (['加湿器'], 'humidifier'),
      (['除湿机'], 'dehumidifier'),
      (['扫地机', '扫拖', '吸尘器', '洗地机', '戴森'], 'robot_vacuum'),
      (['吹风机', '电吹风'], 'hair_dryer'),
      (['电饭煲', '电饭锅'], 'rice_cooker'),
      (['咖啡机'], 'coffee_maker'),
      (['微波炉'], 'microwave'),
      (['烤箱'], 'oven'),
      (['空气炸锅'], 'air_fryer'),
      (['电磁炉'], 'induction_cooker'),
      (['破壁机', '榨汁机', '豆浆机'], 'blender'),
      (['取暖器', '暖风机'], 'heater'),
      (['挂烫机', '熨斗'], 'garment_steamer'),
      (['油烟机'], 'range_hood'),
      (['热水器'], 'water_heater'),
      (['吐司', '面包机', '多士炉'], 'toaster'),
      (['洗碗机'], 'dishwasher'),
      (['净水器', '饮水机'], 'water_purifier'),
      (['电水壶', '烧水壶', '养生壶'], 'electric_kettle'),
      (['电视'], 'tv'),
      (['风扇', '循环扇'], 'fan'),
      (['电动牙刷', '牙刷'], 'electric_toothbrush'),
      (['冲牙器', '水牙线'], 'water_flosser'),
      (['剃须刀', '刮胡刀'], 'electric_shaver'),
      (['美容仪'], 'beauty_device'),
      (['保温杯', '水杯'], 'thermos'),
      (['护肤', '面霜', '精华', '乳液', '防晒'], 'skincare'),
      (['香水'], 'perfume'),
      (['口红', '彩妆'], 'makeup_lipstick'),
      (['筋膜枪', '按摩'], 'massage_gun'),
      (['体脂秤', '体重秤'], 'scale'),
      (['血压计', '血压仪'], 'blood_pressure'),
      (['血氧'], 'oximeter'),
      (['瑜伽垫'], 'yoga_mat'),
      (['跳绳'], 'jump_rope'),
      (['泡沫轴'], 'foam_roller'),
      (['护膝'], 'knee_brace'),
      (['暖水袋', '热水袋'], 'hot_water_bag'),
      (['自行车', '公路车', '山地车', '瑞豹'], 'bicycle'),
      (['电动车', '电瓶车', '踏板车'], 'scooter'),
      (['摩托'], 'motorcycle'),
      (['汽车', '新能源'], 'car'),
      (['滑板'], 'skateboard'),
      (['头盔'], 'helmet'),
      (['婴儿车', '童车'], 'stroller'),
      (['电钢琴', '数码钢琴'], 'piano_keyboard'),
      (['黑胶', '唱片'], 'vinyl_record'),
      (['桌游', '棋'], 'board_game'),
      (['手办', '潮玩', '公仔'], 'figurine'),
      (['积木', '乐高'], 'lego_brick'),
      (['钓竿', '鱼竿'], 'fishing_rod'),
      (['篮球'], 'basketball'),
      (['网球拍'], 'tennis_racket'),
      (['露营椅', '折叠椅'], 'camping_chair'),
      (['猫窝', '狗窝', '宠物窝'], 'pet_bed'),
      (['行李箱', '拉杆箱'], 'luggage'),
      (['双肩包', '背包', '书包'], 'backpack'),
      (['斜挎包', '单肩包'], 'crossbody_bag'),
      (['书桌', '升降桌', '办公桌'], 'desk'),
      (['餐桌', '饭桌'], 'dining_table'),
      (['茶几'], 'coffee_table'),
      (['床头柜'], 'nightstand'),
      (['鞋柜', '鞋架'], 'shoe_rack'),
      (['椅子', '工学椅'], 'chair'),
      (['沙发'], 'sofa'),
      (['衣柜', '衣橱'], 'wardrobe'),
      (['书架', '置物架'], 'bookshelf'),
      (['柜子', '抽屉', '文件柜'], 'file_cabinet'),
      (['台灯', '落地灯'], 'lamp'),
      (['地毯'], 'rug'),
      (['镜子'], 'mirror'),
      (['枕头'], 'pillow'),
      (['被子', '毛毯', '毯子'], 'blanket'),
      (['装饰画', '挂画', '相框'], 'painting_frame'),
      (['垃圾桶'], 'trash_can'),
      (['衣架'], 'clothes_hanger'),
      (['温湿度计', '温度计'], 'smart_thermostat'),
      (['保险箱', '保险柜'], 'safe_box'),
      (['智能门锁', '指纹锁'], 'smart_lock'),
      (['摄像头', '监控'], 'security_camera'),
      (['平底锅', '炒锅', '煎锅'], 'frying_pan'),
      (['汤锅', '砂锅', '炖锅'], 'soup_pot'),
      (['菜刀', '砧板', '菜板'], 'knife_block'),
      (['碗筷', '餐具'], 'bowl_chopsticks'),
      (['酒杯', '红酒杯'], 'wine_glass'),
      (['茶具', '茶壶'], 'tea_set'),
      (['饭盒', '便当'], 'lunch_box'),
      (['调味罐', '调料'], 'spice_jar'),
      (['擀面杖', '打蛋器', '烘焙'], 'baking_set'),
      (['锅铲', '厨具'], 'kitchen_utensils'),
      (['洗衣液', '洗涤剂'], 'laundry_detergent'),
      (['拖把'], 'mop'),
      (['毛巾', '浴巾'], 'towel'),
      (['梳子'], 'hair_brush'),
      (['手账', '记事本', '笔记本'], 'notebook'),
      (['卷尺'], 'tape_measure'),
      (['电钻'], 'electric_drill'),
      (['电池'], 'battery_pack'),
      (['礼盒', '礼物'], 'gift_box'),
      (['工牌', '证件', '身份证'], 'id_card'),
      (['文件夹', '票据'], 'folder'),
      (['t恤', '短袖', '打底'], 'tshirt'),
      (['毛衣', '卫衣', '针织'], 'sweater'),
      (['裤'], 'trousers'),
      (['羽绒服', '棉服'], 'down_jacket'),
      (['皮鞋', '牛津鞋'], 'dress_shoe'),
      (['拖鞋'], 'slippers'),
      (['腰带', '皮带'], 'belt'),
      (['围巾'], 'scarf'),
      (['首饰', '项链', '戒指'], 'jewelry'),
      (['墨镜', '太阳镜'], 'sunglasses'),
      (['机械表', '腕表'], 'classic_watch'),
    ];
    for (final (keywords, slug) in keywordRules) {
      for (final kw in keywords) {
        if (n.contains(kw)) return itemIconValue(slug);
      }
    }
  }
  if (category.contains('药') || category.contains('保健')) {
    return itemIconValue('medicine_pill');
  }
  if (category.contains('数码') || category.contains('电子')) {
    return itemIconValue('laptop');
  }
  if (category.contains('家电')) {
    return itemIconValue('air_conditioner');
  }
  if (category.contains('服饰') || category.contains('鞋包')) {
    return itemIconValue('shirt');
  }
  if (category.contains('厨')) {
    return itemIconValue('bowl_chopsticks');
  }
  if (category.contains('家具') || category.contains('家居')) {
    return itemIconValue('sofa');
  }
  return itemIconValue('package');
}

/// Complete curated 199-slug list included in the AI vision recognition prompt
/// so models return exact catalog slugs.
const itemIconPromptCatalog =
    'laptop,monitor,tablet,smartphone,tws_earbuds,headphones,smart_speaker,'
    'router,mini_pc_nas,desktop_tower,camera,camera_lens,keyboard,mouse,'
    'smartwatch,game_console,power_bank,drone,ssd_drive,usb_hub,charger_gan,'
    'power_strip,printer,e_reader,stylus_pen,tripod,microphone,vr_headset,'
    'fridge,washer,air_conditioner,microwave,toaster,rice_cooker,coffee_maker,'
    'hair_dryer,air_purifier,robot_vacuum,water_purifier,electric_kettle,'
    'dishwasher,projector,tv,fan,air_fryer,oven,induction_cooker,blender,'
    'humidifier,dehumidifier,heater,vacuum_stick,garment_steamer,range_hood,'
    'water_heater,clothes_dryer,desk,chair,sofa,bed,wardrobe,bookshelf,'
    'file_cabinet,lamp,plant,curtain,storage_box,house,office_building,key,pin,'
    'dining_table,coffee_table,nightstand,shoe_rack,stool,mirror,pillow,blanket,'
    'rug,painting_frame,trash_can,clothes_hanger,smart_thermostat,'
    'storage_basket,safe_box,smart_lock,security_camera,coffee_cup,thermos,'
    'frying_pan,soup_pot,knife_block,bowl_chopsticks,wine_glass,tea_set,'
    'lunch_box,spice_jar,baking_set,kitchen_utensils,electric_toothbrush,'
    'skincare,perfume,umbrella,candle,book,pen,scissors,broom,tissue,clock,'
    'luggage,backpack,wallet,package,toolbox,laundry_detergent,mop,towel,'
    'hair_brush,makeup_lipstick,notebook,tape_measure,electric_drill,'
    'battery_pack,gift_box,id_card,folder,electric_shaver,beauty_device,'
    'water_flosser,medicine_pill,capsule,medicine_bottle,eye_drops,ointment,'
    'inhaler,syrup,bandage,thermometer,first_aid,vitamin,syringe,mask,'
    'massage_gun,scale,dumbbell,chinese_medicine,patch_plaster,nasal_spray,'
    'blood_pressure,oximeter,hot_water_bag,yoga_mat,jump_rope,foam_roller,'
    'knee_brace,shirt,dress,jacket,sneaker,boots,glasses,handbag,cap,tshirt,'
    'sweater,trousers,down_jacket,dress_shoe,slippers,belt,scarf,jewelry,'
    'sunglasses,crossbody_bag,classic_watch,bicycle,car,scooter,guitar,'
    'badminton,tent,pet_food,motorcycle,skateboard,helmet,stroller,'
    'piano_keyboard,vinyl_record,board_game,figurine,lego_brick,fishing_rod,'
    'basketball,tennis_racket,camping_chair,pet_bed,controller';

List<IconSpec> searchItemIcons(String query, {String category = 'all'}) {
  final q = query.trim().toLowerCase();
  return itemIconSpecs
      .where((spec) {
        if (category != 'all' && spec.category != category) return false;
        if (q.isEmpty) return true;
        return spec.label.toLowerCase().contains(q) ||
            spec.slug.toLowerCase().contains(q) ||
            spec.keywords.toLowerCase().contains(q);
      })
      .toList(growable: false);
}
