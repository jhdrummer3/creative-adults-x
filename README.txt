Creative Adults X
Version 1.0.0

FOR ADULTS ONLY. Very naughty jokes, sexual content, drinking games, gambling with
pretend tokens, and lessons about making alcohol. You must be 21 or older, or of
legal drinking age where you live.

Primary owners: Joshua Hildebrand (jhdrummer3) and Carol Weeks (carol-weeks).
Free software under the GNU Affero General Public License, version 3 or later.
Made with NVGT, the NonVisual Gaming Toolkit.

Everything is spoken through your screen reader (NVDA, Linda, Orca, or TalkBack on
Android). It also has pictures, mouse and touch for people who can see.


WHAT IS INSIDE

All of these are in one app:

Dirty Blanks: an original fill-in-the-blank party card game with 120 question cards
and 345 very naughty answer cards. One player judges each round. Everyone else plays
their filthiest answer card, and the judge picks the winner. Pass one computer or
phone around, play against computer players, or both. With a keyboard you can also
write your own answer card. Quick Laughs fills in random cards just for fun.

Brew Master Academy: Barrel Bob teaches how 14 drinks are made: red wine, white wine,
beer, mead, hard cider, sake, bourbon whiskey, moonshine, vodka, rum, gin, brandy and
cognac, tequila, and limoncello. Each drink has a lesson read step by step, a quiz,
and Make a Batch, where you choose each step yourself and get a score out of 100 with
a tasting note. The Big Brew Quiz mixes all of them.

Bartender Rush: customers order 32 real cocktails. Tick the right ingredients, then
choose how to mix: shake, stir, build or blend. Every order has a timer. The Recipe
Book teaches every drink.

Party games: Never Have I Ever, Truth or Dare, Would You Rather, Most Likely To, and
Spicy Dice for couples. Anyone can skip any card.

Adult Trivia: 10 questions at a time about sex, booze and grown-up life.

The Velvet Room casino: Blackjack, Naughty Slots, Roulette, Video Poker (Jacks or
Better), Craps, and Higher or Lower. Tokens only, never real money.


SIGN IN, TOKENS, DAILY GOAL AND ACHIEVEMENTS

Each player signs in with a name, and a PIN if they want one. Tokens, best scores,
achievements and the daily goal are saved for each player.

New players start with 2000 tokens.
The daily reward gives 1000 tokens each day, the first time you sign in that day.
The daily goal changes every day, for example win 2 rounds of Dirty Blanks. Finish
it for 500 tokens.
The achievement board has 26 achievements. Each one gives 250 tokens.
You also earn tokens by winning Dirty Blanks rounds and games, making batches,
brewing quizzes, bartending tips, trivia, and casino wins.
Run out of tokens? Roxy lends you 500 once a day.


KEYS

Menus: Up and Down arrows to move, Enter to choose, Escape to go back.
In games: Up and Down hear the answers, Enter chooses, number keys 1 to 9 choose
straight away, R repeats, A reads all the answers, S says the score or your tokens,
Escape pauses.
Bartender Rush and Video Poker: Enter ticks or unticks an ingredient or card, then
choose Mix it or Draw new cards at the end of the list.

On a phone: swipe to move, double tap to choose, Back to go back. Pause TalkBack
while playing so swipes reach the game. Tap and hold to hear the score.

Playing together: put everyone's names in the party list (Settings, or Players in the
game menus). The game says who to pass to. Headphones keep your cards secret.


THE HOSTS

Roxy hosts the party games and casino. A warm rising chime plays before she talks.
Barrel Bob teaches brewing and runs the bar. A low wooden knock plays before he talks.


PLEASE NOTE

Drink responsibly. Never drink and drive. Keep everything consensual.
Brewing beer, wine, mead and cider at home for yourself is legal in all US states,
within limits. Distilling spirits at home is against US federal law without a permit,
and against the law in many other countries. The distilling lessons are for knowledge
and fun. Making liqueurs like limoncello from store-bought alcohol is legal.
Dirty Blanks is an original game. It is not made by or connected to any other card
game company.


WHERE YOUR PROGRESS IS SAVED

Linux and Sona: ~/.local/share/SonaGroop/CreativeAdultsX
Windows: %APPDATA%\SonaGroop\CreativeAdultsX
Android: inside the app's own storage


INSTALL ON SONA

Run sona/install-local.sh. It appears in the menu under Games.
To remove it: sona/install-local.sh remove


FOR DEVELOPERS

Self-test: nvgt tests/test_games.nvgt
Screen test in a private setup: tests/linux_check.sh (see the file for how to run it)
Build: nvgt -c -plinux creative_adults_x.nvgt, nvgt -c -pwindows creative_adults_x.nvgt,
tools/build-android.sh
New sounds: tools/generate_sounds.py (24-bit, 48 kHz uncompressed WAV, all made from
scratch).
