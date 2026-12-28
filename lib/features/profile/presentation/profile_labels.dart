import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';

/// Display text for the keys a profile stores.
extension ProfileLabels on AppLocalizations {
  String gender(String key) => switch (key) {
    GenderKeys.woman => genderWoman,
    GenderKeys.man => genderMan,
    GenderKeys.nonbinary => genderNonbinary,
    // Someone's own words.
    _ => key,
  };

  String meet(String key) => switch (key) {
    GenderKeys.woman => datingWomen,
    GenderKeys.man => datingMen,
    _ => datingNonbinary,
  };

  String topic(LifestyleTopic topic) => switch (topic) {
    LifestyleTopic.drinking => lifestyleDrinking,
    LifestyleTopic.smoking => lifestyleSmoking,
    LifestyleTopic.cannabis => lifestyleCannabis,
    LifestyleTopic.exercise => lifestyleExercise,
    LifestyleTopic.kids => lifestyleKids,
  };

  String lifestyle(String choice) => switch (choice) {
    'yes' => lifestyleYes,
    'socially' => lifestyleSocially,
    'no' => lifestyleNo,
    'sometimes' => lifestyleSometimes,
    'often' => lifestyleOften,
    'rarely' => lifestyleRarely,
    'have' => lifestyleHaveKids,
    'want' => lifestyleWantKids,
    _ => lifestyleNotSure,
  };

  String interest(String key) => switch (key) {
    'brunch' => interestBrunch,
    'trivia' => interestTrivia,
    'karaoke' => interestKaraoke,
    'hiking' => interestHiking,
    'concerts' => interestConcerts,
    'wine_bars' => interestWineBars,
    'bowling' => interestBowling,
    'mini_golf' => interestMiniGolf,
    'cooking' => interestCooking,
    'gaming' => interestGaming,
    'dancing' => interestDancing,
    'coffee' => interestCoffee,
    'beach' => interestBeach,
    'comedy' => interestComedy,
    'road_trips' => interestRoadTrips,
    'thrifting' => interestThrifting,
    'yoga' => interestYoga,
    _ => interestSports,
  };

  String prompt(String key) => switch (key) {
    'ideal_double_date' => promptIdealDoubleDate,
    'friend_describes_me' => promptFriendDescribesMe,
    'duo_known_for' => promptDuoKnownFor,
    'go_to_karaoke' => promptGoToKaraoke,
    'never_say_no' => promptNeverSayNo,
    'best_story' => promptBestStory,
    'perfect_sunday' => promptPerfectSunday,
    'hidden_talent' => promptHiddenTalent,
    'win_me_over' => promptWinMeOver,
    _ => promptDebateTopic,
  };

  ({String title, String detail}) goal(String key) => switch (key) {
    'serious' => (title: goalSerious, detail: goalSeriousDetail),
    'fun' => (title: goalFun, detail: goalFunDetail),
    'friends' => (title: goalFriends, detail: goalFriendsDetail),
    _ => (title: goalUnsure, detail: goalUnsureDetail),
  };
}
