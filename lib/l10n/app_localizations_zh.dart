// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '甲虫数学冒险';

  @override
  String get titleBeetle => '甲虫';

  @override
  String get titleMathAdventure => '数学冒险';

  @override
  String get startGame => '开始游戏';

  @override
  String get worldTravelGallery => '世界旅行相册';

  @override
  String get howToPlay => '玩法说明';

  @override
  String get howToPlayShort => '点击跳跃 · 水果→答题 · 收集进化！';

  @override
  String get howToPlayLong => '点击跳跃 · 吃水果出数学题\n答对 +水果 · 答错 -水果 · 收集进化！';

  @override
  String get evolutionStages => '进化阶段';

  @override
  String get evolutionBaby => '幼虫';

  @override
  String get evolutionYoung => '小甲虫';

  @override
  String get evolutionAdult => '甲虫';

  @override
  String get evolutionGolden => '黄金甲虫';

  @override
  String get evolutionLegendary => '传说甲虫';

  @override
  String get evolutionBabyShort => '幼虫';

  @override
  String get evolutionYoungShort => '幼年';

  @override
  String get evolutionAdultShort => '成年';

  @override
  String get evolutionGoldenShort => '黄金';

  @override
  String get evolutionLegendaryShort => '传说';

  @override
  String get helloIAmBabyLarva => '你好！我是一只小幼虫！';

  @override
  String get whatIsYourName => '你叫什么名字？';

  @override
  String get enterYourName => '请输入你的名字！';

  @override
  String get niceToMeetYou => '很高兴认识你！';

  @override
  String welcomePlayer(String name) {
    return '$name，很高兴认识你！';
  }

  @override
  String get letsGoOnAdventure => '我们一起去冒险吧！';

  @override
  String get solveMathToGrow => '做数学题可以帮我长大哦！';

  @override
  String get startAdventure => '开始冒险！';

  @override
  String get fartSound => '噗！';

  @override
  String nextEvolutionCount(int count) {
    return '距离下次进化还差$count个';
  }

  @override
  String get maxEvolution => '最强进化！';

  @override
  String get correct => '答对了！🎉';

  @override
  String get wrong => '答错了！😢';

  @override
  String get paused => '暂停';

  @override
  String get continueGame => '继续';

  @override
  String get goHome => '回首页';

  @override
  String get galleryTitle => '🌍 世界旅行相册';

  @override
  String collectedPhotos(int collected, int total) {
    return '已收集：$collected / $total';
  }

  @override
  String collectedPieces(int collected, int total) {
    return '拼图碎片：$collected / $total';
  }

  @override
  String get complete => '完成！';

  @override
  String get lockedPhotoHint => '成为传说甲虫\n开始环游世界吧！';

  @override
  String thankYouPlayer(String name) {
    return '$name，谢谢你和我一起玩！';
  }

  @override
  String get thankYou => '谢谢你和我一起玩！';

  @override
  String get newPhotoAcquired => '🎉 获得新照片！🎉';

  @override
  String get bonusPhoto => '🎁 额外奖励照片！🎁';

  @override
  String get newPuzzlePieceAcquired => '🧩 获得新拼图碎片！🧩';

  @override
  String get allPuzzlesComplete => '🎉 所有拼图完成！🎉';

  @override
  String puzzlePieceProgress(int collected, int total) {
    return '$collected / $total 碎片';
  }

  @override
  String get puzzleComplete => '🎊 拼图完成！🎊';

  @override
  String get goBackHome => '回到首页';

  @override
  String get remainingTime => '剩余时间';

  @override
  String get photoParisLocation => '巴黎，法国';

  @override
  String get photoParisDescription => '在埃菲尔铁塔前';

  @override
  String get photoTokyoLocation => '东京，日本';

  @override
  String get photoTokyoDescription => '在樱花树下';

  @override
  String get photoNewyorkLocation => '纽约，美国';

  @override
  String get photoNewyorkDescription => '与自由女神像合影';

  @override
  String get photoSydneyLocation => '悉尼，澳大利亚';

  @override
  String get photoSydneyDescription => '在歌剧院前';

  @override
  String get photoRomeLocation => '罗马，意大利';

  @override
  String get photoRomeDescription => '在斗兽场前';

  @override
  String get photoCairoLocation => '开罗，埃及';

  @override
  String get photoCairoDescription => '与金字塔合影';

  @override
  String get photoRioLocation => '里约，巴西';

  @override
  String get photoRioDescription => '在基督像前';

  @override
  String get photoLondonLocation => '伦敦，英国';

  @override
  String get photoLondonDescription => '与大本钟合影';

  @override
  String get settings => '设置';

  @override
  String get parentVerification => '家长验证';

  @override
  String get parentVerificationHint => '请解答以下问题';

  @override
  String get solveToAccess => '请解题以访问设置';

  @override
  String get verificationFailed => '答案不正确';

  @override
  String get requiredFruits => '吃的水果数';

  @override
  String get fruitsForEnding => '结局水果数';

  @override
  String get save => '保存';

  @override
  String get resetToDefaults => '恢复默认值';

  @override
  String get settingsSaved => '设置已保存';

  @override
  String get settingsReset => '设置已重置';

  @override
  String get stage => '阶段';
}
