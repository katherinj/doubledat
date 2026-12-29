/// What a new password has to meet, in the order shown. The server also checks the length, and refuses leaked
/// passwords where that check is turned on.
enum PasswordRule { longEnough, notCommon, matches }

const minPasswordLength = 8;

/// The server can't take longer ones.
const maxPasswordLength = 72;

/// The rules [password] and its repeat [confirmation] meet so far.
Set<PasswordRule> metPasswordRules(String password, String confirmation) => {
  if (password.length >= minPasswordLength) PasswordRule.longEnough,
  if (password.isNotEmpty && !_isCommon(password)) PasswordRule.notCommon,
  if (password.isNotEmpty && password == confirmation) PasswordRule.matches,
};

bool _isCommon(String password) {
  final lower = password.toLowerCase();
  // One character over and over, such as "aaaaaaaa".
  return lower.split('').toSet().length == 1 || _common.contains(lower);
}

/// The most used passwords of 8 characters or more. Shorter ones already fail on length.
const _common = {
  '12345678', '123456789', '1234567890', '0123456789', '12341234', '12344321', '123123123', '11223344', //
  '87654321', '987654321', '147258369', '123654789', '123qwe123', '1q2w3e4r', '1q2w3e4r5t', '1qaz2wsx',
  'q1w2e3r4', 'qwertyui', 'qwertyuiop', 'qwerty12', 'qwerty123', 'qwerty1234', 'asdfghjk', 'asdfghjkl', 'zxcvbnm1',
  'abcd1234', 'abc12345', 'abcdefgh', 'abcdefg1', 'a1b2c3d4', 'aa123456', 'password', 'password1', 'password12',
  'password123', 'password1!', 'password!', 'passw0rd', 'p@ssw0rd', 'p@ssword', 'changeme', 'letmein1', 'letmein123',
  'welcome1', 'welcome123', 'iloveyou', 'iloveyou1', 'iloveyou2', 'sunshine', 'sunshine1', 'princess', 'princess1',
  'football', 'football1', 'baseball', 'baseball1', 'basketball', 'superman', 'superman1', 'batman123', 'pokemon1',
  'starwars', 'trustno1', 'whatever', 'computer', 'internet', 'samsung1', 'michael1', 'jennifer', 'jessica1',
  'charlie1', 'chocolate', 'butterfly', 'liverpool', 'dragon123', 'monkey123', 'shadow123', 'master123', 'admin123',
  'administrator', 'babygirl', 'babygirl1', 'lovelove', 'loveyou1', 'mynoob123', 'doubledat', 'doubledate',
};
