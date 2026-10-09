/// คำแปลภาษาอังกฤษของบทความ (key = id ของบทความ)
class ArticleEn {
  final String title;
  final String excerpt;
  final String body;
  const ArticleEn(this.title, this.excerpt, this.body);
}

const Map<String, ArticleEn> kArticlesEn = {
  'social-battery': ArticleEn(
    'Getting to Know Your "Social Energy"',
    'Why being around lots of people tires you out more than you expect, and how to spot the warning signs',
    'For introverts, socializing is an activity that "uses" energy rather than one that "restores" it, as it often does for extroverts. Understanding this is the first step toward not blaming yourself when you feel like going home soon after arriving at a gathering.\n\nSigns that your social energy is running out include feeling tired even though you haven\'t done anything physical, answering questions more slowly, wanting a quiet place to be alone, or getting irritated more easily than usual. Noticing these signs early helps you plan a break before you truly run out of steam.\n\nTry logging every social event in the Social Energy Tracker in this app. It will help you see your own pattern more clearly, such as how many events a day you can handle before your energy drops sharply.',
  ),
  'say-no': ArticleEn(
    'How to Decline an Invitation Without Feeling Guilty',
    'Polite ways to say no to an invitation without explaining yourself at length',
    'Many people feel guilty every time they decline an invitation, worried that others will think they are unfriendly. In truth, knowing your limits and declining politely is something you can do without guilt.\n\nSimple phrases that work well: "Thanks for inviting me, but I need some personal downtime that day," or "I need to recharge for now, let\'s go together next time." The key is that you don\'t need a long explanation or a complicated excuse. A short, sincere sentence usually works better.\n\nIf you\'re worried about hurting the relationship, offer an alternative, such as meeting one-on-one later. This usually feels more comfortable for introverts than being in a big group.',
  ),
  'deep-talk': ArticleEn(
    'Why Introverts Prefer Deep Conversations Over Small Talk',
    'Tiring small talk vs. meaningful conversation: what\'s the difference?',
    'Small talk often takes a lot of social processing energy, because you have to read the mood, pick safe topics, and keep the rhythm of the conversation going the whole time. For many introverts, this is more tiring than talking about something with real depth.\n\nDeep conversations tend to energize introverts more, because they get to think fully and feel genuinely connected to the other person instead of just chatting in passing.\n\nIf you find yourself in a situation where small talk is unavoidable, try the "Conversation starters" feature in this app to find slightly deeper topics. It can make the conversation more interesting and less forced.',
  ),
  'alone-time': ArticleEn(
    'Being Alone Is Not the Same as Being Lonely',
    'Telling apart "wanting to be alone" and "feeling isolated", and why it matters',
    'Many people confuse "choosing to be alone" with "feeling lonely", but they are different things. Being alone while feeling calm, energized and content is a good sign that you are taking care of yourself, not a sign of a social problem.\n\nSeveral studies suggest that introverts who get enough time alone tend to be more creative, make better decisions, and return to socializing with more energy than before.\n\nNotice which solo activities truly "recharge" you, such as reading, walking, listening to music or doing a hobby, and schedule them regularly, like important appointments with yourself.',
  ),
  'workplace': ArticleEn(
    'Surviving an Open Office',
    'Ways to cope with a workplace full of noise and people all day',
    'An open office can be a challenge for introverts, because you have to deal with noise and constant interaction without any private space.\n\nTechniques that help include wearing headphones to signal that you\'re focusing, scheduling tasks that need deep concentration for the quietest hours (such as early morning), and finding a backup quiet spot, like an empty meeting room or a calm corner, for short breaks during the day.\n\nRemember that asking for personal space now and then is perfectly normal. Telling your team lead directly that you sometimes need quiet focus time is usually met with more understanding than you\'d expect.',
  ),
  'recharge-ideas': ArticleEn(
    '10 Recharging Activities for Introverts',
    'Easy ideas for restoring your social energy that don\'t take much time',
    'Sometimes just 15-30 minutes of free time is enough to recharge a little. Try adapting these activities:\n\n1. Take an aimless walk by yourself\n2. Listen to music or a podcast you like, undisturbed\n3. Write a few lines about how you feel\n4. Sit quietly with a warm drink\n5. Draw or make a small craft\n6. Read a few pages of a book\n7. Stretch or breathe deeply for 5 minutes\n8. Tidy up your workspace or room\n9. Silence your phone notifications for a while\n10. Spend quiet time with a pet or a plant you love\n\nPick one or two to do after logging a social event in the app, and your energy should come back faster.',
  ),
  'introvert-vs-shy': ArticleEn(
    'Introvert and "Shy" Are Not the Same',
    'Tell apart enjoying calm from fearing judgment',
    'Introversion is a way of recharging: you feel energized when you\'re by yourself. Shyness is worry or fear of being judged in front of others. The two can happen together, but they don\'t always come as a pair.\n\nAn introvert who isn\'t shy may chat easily with strangers, then need quiet time afterward to recharge. A shy person may badly want to join the conversation but not dare to start for fear of saying the wrong thing.\n\nTry asking yourself, "If no one were judging me at all, would I want to be there?" If the answer is "yes", the issue may be worry rather than a preference for solitude, and practicing a little at a time can help.',
  ),
  'introvert-myths': ArticleEn(
    '5 Myths About Introverts',
    'Introverts don\'t hate people, and they aren\'t always bad speakers',
    'The first myth is that "introverts hate socializing". In truth, many love meeting close friends; they simply use up their energy faster and need time to rest afterward.\n\nThe second is that "introverts are bad at speaking". Many are excellent storytellers or presenters when they can prepare and talk about something they care about. The third is that "introverts don\'t want friends", which isn\'t true; they simply choose to have fewer, closer ones.\n\nThe fourth is that "introverts can\'t lead". Many successful leaders are introverts because they listen well and think things through. The fifth is that "you have to become an extrovert", which isn\'t necessary. What you need is to understand and manage your own energy.',
  ),
  'overstimulation': ArticleEn(
    'When the World Gets Too Loud: Understanding Overstimulation',
    'How too much sound, light and crowd can make your head feel foggy',
    'Sometimes in a crowded, noisy, brightly lit place you feel irritated, foggy, or desperate to leave right away. That is overstimulation, which introverts experience easily because the brain processes the surroundings in great detail.\n\nCommon signs include not understanding what people are saying, being unable to decide even simple things, a racing heart, or sudden irritability. These signs don\'t mean you are weak; they mean it\'s time for a break.\n\nBasic ways to cope: step out somewhere quiet for 5-10 minutes, drink water, breathe slowly, put on noise-cancelling headphones, or close your eyes for a moment. Catching it early helps you avoid reaching the point of exhaustion where you can\'t function.',
  ),
  'inner-world': ArticleEn(
    'The Rich Inner World of Introverts',
    'Loving to think, imagine and reflect is a strength',
    'Many introverts have a rich, sensitive inner world. They like to reflect, imagine, and notice details others overlook. This ability is the source of good writing, art, planning and careful problem solving.\n\nOne thing to watch: sometimes overthinking turns into looping worry. Notice when your thoughts help you generate ideas and when they start going in circles and wearing you out.\n\nWriting your thoughts in a notebook or in the app\'s journal is a simple way to organize your inner world. It makes your thinking clearer and makes it easier to let go of what you don\'t need.',
  ),
  'ambivert': ArticleEn(
    'What If You\'re Not Fully Introvert or Extrovert?',
    'Everyone is on a spectrum, and the situation matters too',
    'Being introvert or extrovert isn\'t an on/off switch but a spectrum. Many people sit in the middle and are called ambiverts: some days they want to see people, some days they want quiet.\n\nSocial energy also changes with life stages and circumstances. During a heavy work period you may need more private time, while with people you trust you may open up more than usual.\n\nThe quiz in the app is only a snapshot of one moment, not a label you wear forever. Retake it from time to time and see how the results change as your life changes.',
  ),
  'know-your-limit': ArticleEn(
    'Set Your Own Social Limits',
    'Know how much you can handle per day and per week, and respect it',
    'Everyone has a different social "quota". Some people can handle two outings a week, others just one. What matters is knowing your own number instead of comparing yourself with others.\n\nTo find it, look back over 2-3 weeks and notice when you started feeling drained or irritable, then check how many social events came before that. The data from the Social Energy Tracker in the app helps a lot here.\n\nOnce you know your limit, plan ahead: leave a rest day after a big event, or pick the most important invitations first. Respecting your limits isn\'t selfish; it saves your energy for the people who matter.',
  ),
  'small-talk-tips': ArticleEn(
    'Starting a Conversation Without Forcing Yourself',
    'Small tricks that make small talk lighter',
    'If you feel stiff when starting a conversation, begin with what\'s in front of you, such as the place, the food, or the event you\'re both at. An open question like "What brought you to this event today?" makes it easy for the other person to keep going.\n\nA strength of introverts is listening. Use it: listen closely, then ask follow-up questions based on what they said. Most people enjoy talking about themselves and will feel good about the conversation.\n\nDon\'t be afraid of a little silence; it\'s normal. And ending a conversation politely, such as "Great talking to you, I\'m going to grab some water," is a skill you can practice.',
  ),
  'listening-strength': ArticleEn(
    'The Power of Listening',
    'Why listening is a strength in relationships',
    'Listening attentively is rare and valuable. Many introverts do it naturally because they don\'t rush to interrupt and they pay attention to the details of what the other person says.\n\nSimple techniques: nod, make comfortable eye contact, briefly reflect back what you heard, such as "That sounds exhausting," and leave space for them to continue, without rushing to give advice.\n\nHowever, listening all the time can wear you out without you noticing. Try sharing a little of your own story too, so the relationship stays balanced on both sides.',
  ),
  'group-events': ArticleEn(
    'Getting Through Large Gatherings',
    'Planning before, during and after the event',
    'Before the event, set a small goal such as "talk to two or three people" instead of trying to greet everyone, and decide in advance when you\'ll leave. Having a clear exit greatly reduces pressure.\n\nDuring the event, arrive a bit early while it\'s still quiet, choose one-on-one or small-group chats, and take short breaks now and then, like going to the restroom or stepping outside for 5 minutes.\n\nAfterward, give yourself time to recover without guilt. If you know you\'ll be tired, don\'t schedule anything right after. If things get too intense, use the fake call feature in the app to excuse yourself politely.',
  ),
  'close-friends': ArticleEn(
    'Fewer Friends, Closer Bonds',
    'The quality of relationships matters more than the number',
    'Introverts are often good at building deep friendships with a small number of people rather than knowing hundreds. That isn\'t a flaw. A few close friends who understand you can give plenty of warmth.\n\nTo maintain friendships without burning out, try light-touch ways: send a short message to check in, share a photo or song that reminded you of them, or have dinner together one-on-one from time to time.\n\nTell your friends honestly that you need personal time and that it doesn\'t mean you don\'t care about them. Good friends usually understand, and being direct prevents misunderstandings.',
  ),
  'after-argument': ArticleEn(
    'Take a Breath Before Replying in a Conflict',
    'Introverts often need time to think before speaking, and that\'s okay',
    'In a conflict, many introverts need time to process before responding. If pushed to answer immediately, they may say something that doesn\'t match what they think, or go silent.\n\nTry politely saying, "I need a little time to think, and I\'ll come back to talk," and set a clear time, such as after dinner or tomorrow morning, so they know you\'re not avoiding the problem.\n\nDuring the pause, write down what you want to say and choose words that won\'t hurt. A calm conversation usually goes better than a reply made in the heat of the moment.',
  ),
  'meeting-survival': ArticleEn(
    'Lots of Meetings, Still Have Energy',
    'Make meetings less draining while still taking part',
    'Long meetings are among the activities that drain introverts the most. Preparing ahead helps, for example reading the agenda beforehand and having one or two points ready to share.\n\nIf cutting into the discussion isn\'t your thing, send your comments by chat or email before or after the meeting, or use a short opener like "Let me add one point on this" to find your moment.\n\nAfter a big meeting, give yourself 10-15 minutes to rest before getting back to work. If possible, ask to cut unnecessary meetings, or suggest summarizing in writing instead.',
  ),
  'remote-work': ArticleEn(
    'Working From Home in Balance',
    'The upsides of working alone and what to watch out for',
    'Working from home suits many introverts, since you can control your environment: it\'s quiet, easy to focus, and you don\'t spend energy socializing in the office.\n\nBut there are things to watch. Being alone for too long can make connections with coworkers fade. Try short video calls or an online coffee chat with coworkers from time to time.\n\nSet clear start and end times for work, stand up and walk every hour, and go outside a little each day so your body and mind don\'t stay still for too long.',
  ),
  'self-promotion': ArticleEn(
    'Talking About Your Work Without Feeling Awkward',
    'Introverts tend to be modest, but good work should still be seen',
    'People who work quietly are often overlooked, not because the work isn\'t good but because no one knows what they did. Stating your results plainly isn\'t bragging; it\'s sharing information.\n\nTry keeping a weekly note of your small wins, then summarize them in a short message to your manager from time to time. Writing is usually more comfortable than speaking for introverts.\n\nUse facts and numbers, such as "reduced report time from 2 hours to 30 minutes". It sounds credible and doesn\'t feel like boasting.',
  ),
  'deep-focus': ArticleEn(
    'Protect Your Deep Focus Time',
    'Use your ability to concentrate as an advantage at work',
    'Many introverts excel at work that needs long stretches of concentration, such as writing, analysis or design. That ability is very valuable in an age when people are easily distracted.\n\nTo protect your focus time, block out about 90 minutes in your calendar with notifications off, set your status to focusing, and tell your team when you\'ll be back to reply.\n\nDo your most demanding thinking when your energy is best, and save replying to messages and light tasks for when you start to tire.',
  ),
  'good-sleep': ArticleEn(
    'Sleep Well to Have Energy for People',
    'Good rest helps your social energy last longer',
    'When you don\'t sleep enough, your tolerance for noise and people drops noticeably. For introverts, whose social energy is already limited, good sleep is especially important.\n\nTry simple routines: go to bed and wake up at similar times every day, dim screens for about 30 minutes before bed, and avoid coffee in the evening.\n\nOn nights when you have social plans, make up for it by going to bed earlier the next day. If you have ongoing sleep problems for a long time, consult a doctor.',
  ),
  'nature-walk': ArticleEn(
    'A Walk in Nature Really Can Recharge You',
    'No need to go far; a nearby park is enough',
    'Spending time somewhere open with trees helps many people feel relaxed and think more clearly. For introverts it\'s an easy recharging activity that needs no one else.\n\nStart with a 15-20 minute walk in a park, along a canal, or on a quiet street near home. Leave your phone in your pocket and notice the sounds, smells and colors around you.\n\nIf you can\'t get outside on some days, a small plant by the window or opening the window to feel the breeze for a moment can help too.',
  ),
  'digital-detox': ArticleEn(
    'Take Breaks From the Online World',
    'Notifications and social media drain social energy too',
    'Scrolling social media or replying to chats constantly is a form of socializing that drains energy without you realizing it, especially when you compare yourself with others.\n\nTry setting phone-free periods, such as the first hour after waking or before bed, turning off unnecessary notifications, and replying to chats in batches instead of instantly.\n\nLet people close to you know you may reply slowly, to avoid misunderstandings. This break doesn\'t cut you off from anyone; it protects the space in your mind.',
  ),
  'journaling-start': ArticleEn(
    'Start Journaling the Easiest Way',
    'Three lines a day is enough',
    'Journaling is something many introverts enjoy, because it\'s a safe conversation with yourself, free of judgment, and it helps you see your emotions more clearly.\n\nYou don\'t need to write much. Try three questions: What happened today? How did I feel? What am I grateful for or proud of today? Just three lines is a good start.\n\nIf you can\'t write anything, write a single word that describes today. Consistency matters more than beauty, and after a while, reading back helps you see your own patterns.',
  ),
  'hobby-solo': ArticleEn(
    'Solo Hobbies That Make You Happy',
    'Find activities that recharge you and give you pride',
    'Hobbies are a safe space where you can fully be yourself, and they\'re often a great source of energy. Think photography, music, gardening, cooking, gaming or building models.\n\nPick activities where time passes without you noticing; that\'s often a sign you really love them. And you don\'t need to be good at it before you can enjoy it.\n\nHobbies can also be a bridge to like-minded friends. When you\'re ready, try an online group or a small activity with the same interest, and conversations will start much more easily.',
  ),
  'breathing-reset': ArticleEn(
    'Reset Your Mind in 2 Minutes With Breathing',
    'A simple technique you can do anywhere, even in a meeting',
    'When you feel tense or start to tire, breathing slowly helps your body relax, and no one will notice you doing it.\n\nTry breathing in through your nose for a count of 4, holding for 2, then slowly breathing out through your mouth for 6. Repeat 5-6 rounds while letting your shoulders and jaw relax.\n\nDo it when your energy starts to dip, before a meeting, or after a tiring conversation. If you feel dizzy, stop and go back to normal breathing.',
  ),
  'energy-audit': ArticleEn(
    'Audit Your "Energy Budget"',
    'List what drains and what refuels you, then balance them better',
    'Think of your energy like a budget: expenses are what drain you, and income is what refuels you. Start by writing two columns. One lists activities that tire you, such as long meetings, parties, or answering chats all day. The other lists things that feel good, such as reading, walking, or listening to music.\n\nWhat\'s interesting is that some things drain you without you noticing, like scrolling social media or having to act cheerful all the time, while some things you assumed were boring may refuel you more than you thought.\n\nOnce you see the big picture, cut the expenses you can and add small bits of income to each day. You don\'t have to change your whole life; just make sure the refueling side isn\'t far smaller than the draining side.',
  ),
  'quiet-confidence': ArticleEn(
    'Quiet Confidence',
    'You don\'t have to be loud to be confident',
    'People often assume confidence has to look flashy and loud, but it comes in many forms. Quiet confidence means knowing what you think and what you want, and not needing to prove it to anyone all the time.\n\nIt may look like speaking less but to the point, listening before answering, daring to say "let me think about it," or doing good work without announcing it. These build trust over the long term.\n\nYou can practice by noticing your small wins and telling yourself, "I did well in my own way." Confidence that grows from the inside is usually steadier than confidence that depends on applause.',
  ),
  'social-hangover': ArticleEn(
    'Feeling Drained After Socializing Is Normal',
    'Recognize the "dead battery after the event" feeling and how to recover',
    'Many people have felt tired, irritable or desperate for quiet after a fun event, even though they enjoyed it. This is normal for people who recharge by being alone. Some call it a social hangover.\n\nHow tired you get depends on the size of the event, how long it lasted, and how close you are to the people you met. A big event with strangers is usually more draining than dinner with close friends.\n\nTo recover, accept that you\'re tired and don\'t force yourself to do more. Make some quiet time, drink water, eat something warm, and do a light activity you like. You\'ll usually feel better the next day.',
  ),
  'values-first': ArticleEn(
    'Choose What Truly Matters',
    'When energy is limited, spend it on what has meaning',
    'If your social energy is limited, saying yes to every invitation leaves too little for what really matters. Before accepting, ask yourself, "Do I truly want to go, or do I just feel I should?"\n\nTry writing down the three most important things in your life right now, such as family, work you love, or your health, and use them as a filter. A party that doesn\'t fit any of the three can be declined without regret.\n\nChoosing doesn\'t mean cutting yourself off from others. It means giving your full time and attention to what you chose, instead of spreading yourself thin everywhere.',
  ),
  'sensitivity': ArticleEn(
    'Being Observant and Sensitive Is a Strength',
    'When you notice more than others: the upsides and what to look after',
    'Many introverts are sensitive to detail, whether it\'s other people\'s moods, tone of voice, atmosphere, or small things others overlook. This makes you an understanding friend and a careful worker.\n\nBut sensitivity has a cost. You may absorb other people\'s emotions too much, or tire easily in chaotic places. Knowing you have this trait helps you manage it better.\n\nCreate a safe space for yourself, such as quiet time after a hectic day, and practice telling which feelings are yours and which belong to others, then gently let go of the ones that aren\'t yours.',
  ),
  'stop-comparing': ArticleEn(
    'Stop Comparing Yourself to Social Butterflies',
    'Everyone has their own rhythm and way of recharging',
    'When you see friends who are great at socializing and can talk to anyone, you may start to feel flawed. But this comparison isn\'t fair, because you\'re comparing someone else\'s skill with your own inner feelings.\n\nWhat we see is the outside. We don\'t see the energy they spend or how tired they might feel later. And social skills can be practiced; choosing to spend your energy differently doesn\'t make you lesser.\n\nTry changing the question from "Why am I not as good as them?" to "What strengths do I have that they don\'t?" and then use those strengths fully.',
  ),
  'introvert-relationships': ArticleEn(
    'Tell Your Loved Ones What You Need',
    'Communicating your needs so partners and family understand',
    'People close to us often misread it when we want to be alone, thinking we\'re angry, falling out of love, or uninterested. Explaining ahead of time helps a lot, for example, "My quiet time isn\'t about you; it\'s how I recharge."\n\nTry agreeing on a simple signal together, such as a short phrase like "I need an hour," with reassurance that you\'ll come back. When the other person knows alone time isn\'t pulling away, they feel safer.\n\nDon\'t forget to ask about their needs too. Some people recharge by being together. A middle ground, such as being in the same room but doing your own things, works well for many couples.',
  ),
  'kind-self-talk': ArticleEn(
    'Speak to Yourself More Kindly',
    'Turn the critical voice in your head into a friend\'s voice',
    'Many introverts have a harsh critic in their head: "Why did I say that?" or "Did I seem weird just now?", especially after socializing. Too much reflection can turn into punishing yourself.\n\nTry asking, "If a close friend told me this story, what would I say to them?" and say that to yourself. It is usually much gentler and fairer than what we say to ourselves.\n\nIf the thoughts loop and keep you awake, write them on paper and add a kind reply underneath. If negative thoughts feel intense and last a long time, talking to a professional is a good option.',
  ),
  'introduce-yourself': ArticleEn(
    'Introducing Yourself Without Forcing It',
    'A short, natural intro you can prepare ahead',
    'Introducing yourself to new people is often the tensest moment because you don\'t know what to say. A simple fix is to prepare a short line ahead of time with three parts: your name, what you do or enjoy, and a question that invites a reply, such as "Hi, I\'m Min, I work in design. What about you?"\n\nPractice it in your head or in front of a mirror a few times. It will come out smoother in the moment, and you won\'t have to think on the spot under pressure.\n\nRemember that the other person is usually just as nervous. A smile and genuine interest are often enough to relax the atmosphere.',
  ),
  'texting-balance': ArticleEn(
    'Texting or Calling: Choose What Fits Your Energy',
    'Use texting to your advantage without cutting yourself off',
    'Many introverts find typing easier than calling or talking face to face because it gives time to think and compose. That\'s a fine option, especially for simple matters or things you want on record.\n\nBut some topics suit voice better, such as sensitive matters, misunderstandings, or important news. Tone of voice helps the other person understand your intent.\n\nTry switching to fit the situation: use text on low-energy days, and call or meet on days when you have energy and the matter is important. This balance keeps relationships healthy without wearing you out.',
  ),
  'graceful-exit': ArticleEn(
    'Leaving Politely',
    'Phrases and timing that let you exit without awkwardness',
    'Leaving an event or conversation doesn\'t require waiting for everything to end. A good moment is a natural pause, such as after a story ends or before the next dish arrives.\n\nPhrases that work: "It was great seeing you, I\'ll head out now, I have something to do tomorrow," or "Thanks for inviting me, it was a lot of fun." Short, sincere, and no long excuse needed.\n\nTell the host or one close person before you go; it feels more complete than disappearing. And if things get really tense, the fake call feature in the app can help you excuse yourself naturally.',
  ),
  'family-gatherings': ArticleEn(
    'Family Gatherings',
    'Handling nosy questions and a noisy atmosphere',
    'Family gatherings are often especially heavy, with lots of people, personal questions, and the expectation that you stay until the end. Plan ahead, for example decide how many hours you\'ll stay and find a quiet spot for breaks.\n\nFor questions you\'d rather not answer, prepare a neutral line such as "Nothing certain yet, I\'ll let you know when there\'s news," then steer the topic elsewhere, like asking about their health or what they\'re up to.\n\nHelping with small tasks like washing dishes or prepping food is a great way to have a reason to step out of the group and to spend closer time with people you like instead of in the big circle.',
  ),
  'small-gatherings': ArticleEn(
    'Hosting Small Get-Togethers',
    'Plan meetups that feel comfortable for you',
    'If you want to see friends but not at a big event, take the lead and invite them yourself. You get to decide the time, place and number of people, such as dinner with three or four friends or a movie night at home.\n\nChoose activities with something to do together, like board games, cooking or walking. Activities take the pressure off having to find things to talk about all the time.\n\nSet a gentle end time in advance, such as "Come at six, let\'s have dinner together." Everyone knows the boundaries, and you feel comfortable knowing you\'ll have rest time afterward.',
  ),
  'networking-quiet': ArticleEn(
    'Networking the Introvert Way',
    'Build connections without handing out cards all night',
    'Networking events seem designed for extroverts, but introverts can do well with a different strategy: focus on quality over quantity. Aim for deep conversations with two or three people you\'re genuinely interested in rather than greeting everyone.\n\nBefore you go, look at the speaker or attendee list and choose people you\'d like to meet. After the event, send a short thank-you message mentioning what you talked about, to keep the connection going.\n\nOnline channels work too, such as commenting on posts you care about, joining community groups, or writing articles that share what you know. These give you time to think and compose before communicating.',
  ),
  'phone-anxiety': ArticleEn(
    'Phone Call Anxiety',
    'Make calls easier with a little preparation',
    'Phone calls make many people\'s hearts race, because you have to respond right away, there\'s no time to think, and you can\'t see the other person\'s face. If this is you, it doesn\'t mean you have a problem; it is very common.\n\nThings that help: jot a few short talking points in front of you, prepare an opening and closing line, and pick a time when you\'re not rushed. If possible, text ahead to arrange when you\'ll call.\n\nStart practicing with low-pressure calls, like calling a close friend, then move up to more complex ones. Familiarity gradually reduces the anxiety.',
  ),
  'job-interview': ArticleEn(
    'Job Interviews for Introverts',
    'Prepare so your strengths stand out',
    'Job interviews require talking about yourself and answering on the spot, which isn\'t the home turf of many introverts, but you can prepare. Start by writing four or five real stories about your achievements, problem solving and teamwork, then adapt them to answer many kinds of questions.\n\nPractice answering aloud a few times, alone or with a friend, and arrive early so your mind is settled. During the interview, pausing for a couple of seconds before answering is normal and comes across as thoughtful.\n\nRemember to highlight strengths like listening, planning and focus, with examples of how you\'ve used them to get results.',
  ),
  'presenting': ArticleEn(
    'Presenting Without Being Overly Nervous',
    'Preparation and tricks for stage fright',
    'Speaking in front of a crowd worries many people, introvert or not, but introverts often prepare thoroughly and have solid content, which is an advantage.\n\nRehearse until you\'re familiar, especially the opening and closing lines, as these two parts give the most confidence. Use simple slides, speak slightly slower, and pause to breathe between points. If you\'re nervous, try looking at one friendly face.\n\nAfter the presentation, give yourself time to rest, since being in front of many people uses a lot of energy, and remember to praise yourself for getting through it.',
  ),
  'teamwork-balance': ArticleEn(
    'Balanced Teamwork',
    'Collaborate well without burning out',
    'Teamwork doesn\'t mean talking all the time. Suggest formats that work for everyone, like short agenda-based meetings, and shared documents so people who prefer writing can contribute their views.\n\nTell your team how you work best, such as "If you send details beforehand, I can think and respond better." A good team will understand and adapt.\n\nDivide work by strengths. Introverts often fit analysis, detail checking and documentation, while work needing lots of coordination can be shared with teammates who enjoy it.',
  ),
  'message-boundaries': ArticleEn(
    'Boundaries for Messages and Email',
    'You don\'t have to reply instantly every time',
    'Notifications popping up all day break your concentration and drain energy without you noticing. Try setting times to answer messages, such as three times a day, and turn off notifications during focus periods.\n\nIf you worry about seeming uncaring, tell your team how many hours you take to reply, and provide a phone number for urgent matters. When everyone knows the rules, the pressure to reply immediately drops.\n\nOutside work hours, you can mute work app notifications. Real rest helps you return the next day with better energy.',
  ),
  'lunch-break': ArticleEn(
    'Make Your Lunch Break a Real Break',
    'Use midday to recharge, not to keep socializing',
    'The lunch break should help your body and mind rest, but for introverts, eating with coworkers every day can be another round of socializing. Try alternating, such as two days a week with the team and the rest alone or on a walk.\n\nIf you\'re invited but don\'t want to go, say politely, "I\'ll take some time alone today, I\'ll join tomorrow." Most coworkers understand.\n\nFind a quiet place near work, such as a small park or a calm café. Half an hour like that makes the afternoon much easier.',
  ),
  'career-fit': ArticleEn(
    'Choosing Work That Fits Your Energy',
    'Look for jobs and environments that suit introverts',
    'There is no career an introvert can\'t do, but environment matters a lot. Roles with long stretches of focus time, freedom to arrange your schedule, and clear communication usually suit introverts better than roles meeting new people all day.\n\nWhen considering a job, ask about the real working style: how often are meetings, what are the seats like, can you work remotely? These tell you more than the job title.\n\nIf you\'re already in a job that doesn\'t fit well, you can still adjust, such as asking for dedicated focus time, working from home some days, or changing your role within the team.',
  ),
  'receiving-feedback': ArticleEn(
    'Receiving Feedback Without Getting Discouraged',
    'Listen to criticism mindfully and keep only what helps',
    'Introverts often feel deeply, so criticism heard in a meeting can hurt and stay in your mind for a long time. First, accept that feeling uncomfortable is normal.\n\nAsk for details and examples to separate whether it\'s about the work or about you, such as "Could you give me an example?" and ask for time to think before replying if the feedback came out of the blue.\n\nWrite down what you can use and fix it in small steps, one at a time. What isn\'t useful can be set aside; you don\'t have to carry every word home.',
  ),
  'quiet-morning': ArticleEn(
    'A Quiet Morning for a Gentle Start',
    'Small morning habits that ease you into the day',
    'Waking up to news, notifications and messages right away stimulates the brain before it is fully awake. Try keeping the first 15-30 minutes of the day for yourself, without picking up your phone yet.\n\nThings you can do: drink water, stretch briefly, sip coffee or tea quietly by the window, or write three lines in a journal. Short routines like this settle your mind before a hectic day.\n\nIf you wake up too late for that, five minutes is enough. What matters is making it a steady habit, not doing it perfectly.',
  ),
  'cozy-corner': ArticleEn(
    'Create a Cozy Corner at Home',
    'A small spot that is your safe space',
    'Everyone should have a spot of their own that no one disturbs. It could be a favorite chair by the window, a bed with a warm lamp, or a little desk for reading.\n\nSet the atmosphere for resting: warm light, a soft blanket, a small plant, and remove things that make your mind busy. If possible, keep this corner just for relaxing, not for work.\n\nAfter a tiring day, sitting there for ten minutes signals to your body that it is time to rest.',
  ),
  'reading-habit': ArticleEn(
    'Reading a Little Each Day Recharges You',
    'Reading is a quiet space that takes you far',
    'Reading is an activity many introverts love because you can immerse yourself in another world without socializing, whether it\'s fiction, nonfiction or short articles.\n\nIf you\'re short on time, try five pages a day or ten minutes before bed instead of scrolling a screen. For many people it settles the mind and makes falling asleep easier.\n\nDon\'t force yourself through a book you don\'t enjoy. You can always switch, or try an audiobook on days your eyes are tired. Reading should be a pleasure, not homework.',
  ),
  'gentle-movement': ArticleEn(
    'Gentle Movement That Doesn\'t Wear You Out',
    'Exercise that doesn\'t need anyone watching',
    'Moving your body lifts your mood and eases tension without the noisy gym or crowded classes. If you prefer being alone, try brisk walking, light jogging, cycling, or yoga and stretching at home with a guide video.\n\nStart short; ten minutes a day is enough, then slowly build up as your body allows. Choose a time when you\'re not rushed, and always listen to your body.\n\nIf you have a health condition or aren\'t sure what suits you, consult a doctor before starting, and remember the goal is to feel good, not to beat anyone.',
  ),
  'slow-meals': ArticleEn(
    'Eat a Little More Slowly',
    'Let mealtime be a short break in your day',
    'Often we eat while looking at our phones or working, so we don\'t really rest. Try using meals as short breaks: put your phone away, eat slowly, and notice the taste and smell.\n\nIf you eat alone, that\'s perfectly fine. Eating alone is a good time to recover your energy. Put on soft music or just enjoy the quiet.\n\nThis isn\'t about calories or dieting. It\'s about giving yourself time, even if only fifteen minutes.',
  ),
  'gratitude-notes': ArticleEn(
    'Jot Down Small Things You\'re Grateful For',
    'A simple habit that helps you see the good in your day',
    'Try writing down three small things you feel grateful for each day, such as a tasty coffee, a message from a friend, or a quiet moment of rest. They don\'t have to be big.\n\nThis trains your mind to notice more good things without forcing positivity. After a while, reading back through the list is like a little album of your happy moments.\n\nYou can use the daily journal in the app. Write it before bed and close the day with a warm feeling.',
  ),
  'weekend-reset': ArticleEn(
    'A Weekend That Resets Your Energy',
    'Plan days off to actually rest instead of filling them with appointments',
    'Days off should recharge you, but often we fill them up and head back to work more tired than before. Try limiting social plans to one per weekend, with the rest as your own time.\n\nSchedule recharging activities in advance like important appointments, such as half a day for a hobby or a quiet walk, and leave some gaps with nothing planned.\n\nOn Sunday night, prepare a little for Monday and go to bed early. Starting the week with a ready mind makes the whole week lighter.',
  ),
};
