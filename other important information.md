
===========================================
harm probality
=====================
HIGH >= 0.60
MEDIUM >= 0.30
LOW < 0.30

============================================
Analyst investigates
but cannot decide.

DPO decides
because DPO owns the legal decision.

Communications talks to customers
but cannot see confidential investigation material.


=======================================================
who can acess what 
=============================
              SECURITY INCIDENT
                     │
                     ▼
           ┌──────────────────┐
           │ SECURITY ANALYST │
           └──────────────────┘
                     │
          Queue → Detail → Assessment
                     │
              5 AI calls
                     │
                     ▼
              PENDING_DECISION
                     │
                     │ Analyst cannot cross
                     │ decision boundary
                     ▼
           ┌─────────────────┐
           │       DPO       │
           └─────────────────┘
                     │
           Reviews complete evidence
                     │
                     ▼
       ┌─────────────┼────────────────────┐
       ▼             ▼                    ▼
 RECORD ONLY    NOTIFY REGULATOR   REGULATOR + CUSTOMERS
       │             │                    │
    RECORDED       NOTIFIED        customer notice
                                         │
                                  regulator filing
                                         │
                                         ▼
                             NOTIFIED_AND_DISCLOSED
                                         │
                                         ▼
                         ┌────────────────────────┐
                         │ COMMUNICATIONS AGENT   │
                         └────────────────────────┘
                                         │
                              Response Chat
                                         │
                              published notice only
                                         │
                              customer communication


session token are coming from 
======================================================
token = secrets.token_urlsafe(config.SESSION_TOKEN_BYTES)
==============================================================
"The session token is generated in the sign-in endpoint after successful password authentication. We use Python's secrets.token_urlsafe() with 24 random bytes. The token is stored against the user's account in the database and is also returned to the frontend. For every later protected request, the frontend sends it in the X-Session-Token header. The backend uses that token to find the user and role, and then permissions.py performs authorization. On sign-out, the token is cleared from the database, so it can no longer be reused."

=========================================================
RBAC: yes, this is your authorization model

What RBAC is: Role-Based Access Control. Permissions are given to roles, not to individual people. Each user has one role, and gets that role's permissions.


What JWT is: a JSON Web Token is a signed token that carries the user's data inside it, such as username, role and expiry time. The server signs it with a secret key. On each request, the server checks the signature and reads the role straight from the token, without looking anything up in a database
===================================================
What your project uses instead: an opaque session token, which is just a random string with no information inside it.

Why the session token fits this project: sign-out must make the token useless immediately, and each user should have only one active session. Both are simple with a database token. With JWT you'd need a blacklist or short expiry to achieve the same.

Your version is sometimes called area-based RBAC: instead of a permission for every single endpoint, endpoints are grouped into areas, and roles get areas.

We don't use JWT. After a successful PBKDF2 password check, we generate a random 24-byte session token with Python's secrets module and store it on the user's account. Every request sends it in the X-Session-Token header, and the server looks it up to find the user and role. That makes sign-out instant, because we just clear the token. For authorization we use role-based access control: three roles, and each role is mapped to a set of areas in config. Every request's path and method are mapped to an area, and the guard returns 403 if the role doesn't have that area. Only the DPO has the decision area. If I extended it, I'd add an expiry time to the session token."



routes.py is the orchestration layer of the API. At startup it builds the LangGraph workflow, reads procedure deadlines from the vector store and ranks the incident queue. Sign-in verifies passwords with PBKDF2 and issues an opaque session token. Every protected request then goes through a shared authentication and RBAC guard. The queue and incident-detail endpoints use deterministic tools, the three ML models and RAG without an LLM call. Starting an assessment runs five LangGraph agents and pauses at the DPO gate. The decision endpoint resumes that same graph only for the DPO. Chat uses conversation memory, document RAG and one Gemini call, while incident status comes from the database. Finally, repository functions provide the complete audit trail for assessments, decisions, LLM calls and chat turns."







========================================




answers


Accent Neutralization Assessment | Tadasha (Kachnar) Kalinga- 18th November 2026  
Required
Section
Each question carries 1 mark each
3.Why is accent neutralization important in corporate communication?
(1 Point)
To sound sophisticated
To avoid misunderstandings in global communication
To impress clients with vocabulary
To mimic native speakers
4.Which of these is a key benefit of accent neutralization in a professional setting?
(1 Point)
Faster speech delivery
Reduced workplace conflict
Improved clarity in virtual meetings
Avoiding small talk
5.In customer-facing roles, accent neutralization helps:
(1 Point)
Reduce call durations
Build better rapport with clients
Avoid using technical jargon
Increase email efficiency
6.Which medium is most affected by poor pronunciation in corporate communication?
(1 Point)
Emails
Presentations
Conference calls
Reports
7.How does accent neutralization enhance professional image?
(1 Point)
By hiding one's cultural background
By ensuring clarity and confidence in speech
By speaking faster
By avoiding technical terms
8.Which department in an organization benefits the most from accent-neutral communication?
(1 Point)
Human Resources
Marketing
Customer Support
Finance
9.Accent neutralization primarily aims to:
(1 Point)
Remove native accents entirely
Ensure clarity across global teams
Change vocabulary usage
Simplify technical jargon
10.Which skill is most improved with accent neutralization in corporate meetings?
(1 Point)
Listening
Presenting ideas clearly
Writing notes
Organizing meetings
11.Miscommunication due to heavy accents can lead to:
(1 Point)
Improved team dynamics
Loss of business deals
Enhanced negotiation skills
Better cultural understanding
12.What is the biggest challenge in virtual meetings due to strong accents?
(1 Point)
Time zone differences
Misinterpretation of key points
Poor internet connection
Lack of team bonding
13.Which phonetic sound is often a barrier in corporate communication for non-native speakers?
(1 Point)
'th' sound (as in 'think')
'z' sound (as in 'zebra')
's' sound (as in 'sun')
'm' sound (as in 'man')
14.The schwa sound is commonly found in:
(1 Point)
Technical jargon
Stressed syllables
Unstressed syllables
Verbs
15.Which pronunciation issue can confuse clients during presentations?
(1 Point)
Mispronouncing product names
Speaking too softly
Overemphasizing every word
Using too many pauses
16.What role does intonation play in corporate presentations?
(1 Point)
It shows anger
It conveys emotions and clarity
It speeds up speech
It reduces audience engagement
17.During a client call, if your pronunciation is unclear, what is the likely outcome?
(1 Point)
Increased trust
Confusion and dissatisfaction
Improved client retention
Better relationship building
18.Which word contains a silent letter that can cause miscommunication?
(1 Point)
Report
Knife
Develop
Project
19.In corporate speech, the correct stress on syllables ensures:
(1 Point)
Fast delivery
Proper emphasis and clarity
Reduced vocabulary
Complex sentence structure
20.Which tool helps professionals improve pronunciation?
(1 Point)
Grammar textbooks
IPA (International Phonetic Alphabet)
Business magazines
Email templates
21.What is the purpose of minimal pairs in pronunciation training?
(1 Point)
To reduce sentence length
To highlight subtle sound differences
To build confidence
To learn jargon
22.Which vowel sound is often mispronounced in corporate conversations?
(1 Point)
Short ‘i’ (as in ‘sit’)
Long ‘o’ (as in ‘note’)
Schwa sound (as in ‘sofa’)
All of the above
23.Why is active listening critical in international corporate communication?
(1 Point)
To write better emails
To understand accented speech
To reduce technical errors
To shorten meetings
24.Which technique enhances both listening and speaking skills?
(1 Point)
Note-taking
Shadowing
Memorizing scripts
Role-playing
25.What should you do if you don’t understand someone due to their accent?
(1 Point)
Interrupt immediately
Ask politely for repetition
Ignore and move on
Speak louder
26.How can feedback on pronunciation be delivered in corporate settings?
(1 Point)
Publicly in meetings
Through written notes
Privately and constructively
With humor
27.Active listening requires:
(1 Point)
Interrupting frequently
Patience and focus
Taking detailed notes
Speaking more
28.Which challenge arises in virtual meetings due to varying accents?
(1 Point)
Delayed responses
Poor internet connection
Misunderstanding key instructions
High energy bills
29.How can accent issues be minimized during video conferences?
(1 Point)
Speak quickly
Use simple language and clear pronunciation
Avoid eye contact
Use long technical terms
30.Which platform feature helps clarify speech in virtual meetings?
(1 Point)
Chatbox for clarifications
Screen sharing
Muting participants
Virtual backgrounds
31.Which activity is most effective for accent training?
(1 Point)
Watching silent films
Practicing tongue twisters
Writing summaries
Memorizing scripts
32.Shadowing helps improve:
(1 Point)
Sentence structure
Pronunciation and fluency
Listening only
Grammar
33.Role-playing exercises in accent training are useful for:
(1 Point)
Improving spontaneity
Memorizing phrases
Ignoring grammar rules
Enhancing stress patterns
34.During team meetings, neutral accents ensure:
(1 Point)
Better alignment and understanding
Reduced meeting time
Frequent debates
Increased silence
35.What is the primary goal of accent neutralization?
(1 Point)
Remove all accents
Ensure clarity and understandability in speech
Imitate native English speakers
Learn phonetic symbols
36.Which sound is often mispronounced by non-native English speakers?
(1 Point)
/t/
/θ/ (th sound)
/r/
/z/
37.Which of the following is a diphthong?
(1 Point)
/a:/
/i/
/ei/
/b/
38.What is an accent?
(1 Point)
A carryover of speech sounds from your native language to your second language
A speech or language disorder
A personality trait/characteristic
39.Where should the tongue be when making the American /th/ sound?
(1 Point)
behind the teeth
between the upper teeth and the bottom lip
between the teeth
Lying at the bottom of the mouth
40.What part of the mouth should the tongue tip touch when producing the American /r/?
(1 Point)
The tongue tip should tap the back of the teeth
The tongue tip should not touch any part of the mouth
The tongue tip should touch the middle of the roof of the mouth
The tongue tip should be between the teeth.
41.What is intonation?
(1 Point)
The pattern of pitch and stress in a verbal sentence
The volume you speak at, as in: loud, quiet or normal
How well you can hear tones
What tone you use when speaking to others
42.How important is listening to learning a new accent?
(1 Point)
Somewhat important
Not very important
Very important
Doesn't have anything to do with learning an accent
43.In these words how do you make the final sound: eyes, his, lies, begs
(1 Point)
With an s like it is spelt!
The final sound is a z
You leave off the final sound
44.Say the following sentence with the word in red emphasized, and then choose the implied meaning from the intonation. Ginny didn't tell Chas about the car accident.
(1 Point)
Ginny was not the one that told, but maybe someone else told Chas
Ginny lied about the car accident
That there was no car accident
Ginny told some one else (not Chas) about the accident
45.What is linking?
(1 Point)
Two words produced together to sound like one
Two different thoughts linked together
Two consonants are together
The way words are put together in a sentence
46.What is word stress?
(1 Point)
The stress we feel when trying to think of a word
The syllable stressed in multi-syllabic words
The stressing of certain words in a sentence
The change of pitch in a sentence
47.may be defined as a stretch of speech between any two pauses.
(1 Point)
Tone group
Tonic syllable
Intonation
48.A syllable that stands out from amongst the rest of the syllables because it initiates a major change in pitch direction is called.............
(1 Point)
Tone group
Tonic Syllable
Stress
49.Which syllable is typically stressed in the word "photography"?
(1 Point)
pho
to
gra
phy
50.What is the primary function of word stress in English?
(1 Point)
To emphasize every syllable equally.
To distinguish between nouns and verbs (e.g., "CON-vict" vs. "con-VICT").
To ensure all words are pronounced slowly and clearly.
To make speech sound more musical.
51.In the word "interesting," which syllable receives the secondary stress?
(1 Point)
in
te
res
ing
52.Rising intonation at the end of a sentence typically indicates:
(1 Point)
A statement of fact.
A question expecting a "yes" or "no" answer.
A command.
Surprise or disbelief.
53.Falling intonation is most commonly associated with:
(1 Point)
Incomplete thoughts or uncertainty.
Polite requests.
Statements of certainty or completeness.
Expressing enthusiasm or excitement.
54.Which type of intonation is used to express disbelief or surprise?
(1 Point)
Rising-falling
Falling-rising
Level
Rising
55.How does word stress affect intonation?
(1 Point)
It has no significant impact.
Stressed syllables are typically pronounced with higher pitch.
Stressed syllables are always pronounced with lower pitch.
Stressed syllables are spoken more quickly.
56.Which of the following sentences would likely have rising intonation?
(1 Point)
"The weather is beautiful today."
"Are you going to the party?"
"I love pizza."
"She is a talented musician."
57.How can incorrect word stress affect communication?
(1 Point)
It can make the speaker sound unclear or even unintelligible.
It can change the meaning of the word.
Both a) and b)
Neither a) nor b)
58.Why is it important to study word stress and intonation?
(1 Point)
To improve pronunciation and fluency in English.
To understand the nuances of spoken language.
To communicate more effectively with native English speakers.
All of the above.
59.Which of the following is a common challenge faced by learners during accent neutralization?
(1 Point)
Over-pronunciation of vowels.
Consistent use of native language intonation patterns.
Difficulty in distinguishing between similar-sounding words.
All of the above.
60.How can learners overcome the challenge of transferring native language intonation patterns?
(1 Point)
Mimicking native speaker intonation patterns through shadowing and repetition.
Focusing solely on individual sounds and ignoring intonation.
Listening to music and identifying different intonation patterns.
Avoiding listening to native speakers to prevent unconscious imitation.
61.What strategy can help learners overcome the challenge of over-pronunciation of vowels?
(1 Point)
Recording themselves speaking and comparing their pronunciation to native
speakers.
Exaggerating vowel sounds to ensure they are pronounced clearly.
Focusing solely on consonant sounds and neglecting vowels.
Avoiding listening to native speakers to prevent over-pronunciation.
62.How can learners improve their ability to distinguish between similar-sounding words?
(1 Point)
Practicing minimal pair exercises (e.g., ship/sheep, bit/beat).
Focusing on memorizing lists of confusing words.
Avoiding words that are difficult to pronounce.
Relying heavily on context to understand the meaning. give only correct option not explaination 

question
=============================================================

To avoid misunderstandings in global communication
Improved clarity in virtual meetings
Build better rapport with clients
Conference calls
By ensuring clarity and confidence in speech
Customer Support
Ensure clarity across global teams
Presenting ideas clearly
Loss of business deals
Misinterpretation of key points
‘th’ sound (as in ‘think’)
Unstressed syllables
Mispronouncing product names
It conveys emotions and clarity
Confusion and dissatisfaction
Knife
Proper emphasis and clarity
IPA (International Phonetic Alphabet)
To highlight subtle sound differences
All of the above
To understand accented speech
Shadowing
Ask politely for repetition
Privately and constructively
Patience and focus
Misunderstanding key instructions
Use simple language and clear pronunciation
Chatbox for clarifications
Practicing tongue twisters
Pronunciation and fluency
Improving spontaneity
Better alignment and understanding
Ensure clarity and understandability in speech
/θ/ (th sound)
/ei/
A carryover of speech sounds from your native language to your second language
Between the teeth
The tongue tip should not touch any part of the mouth
The pattern of pitch and stress in a verbal sentence
Very important
The final sound is a z
Ginny was not the one that told, but maybe someone else told Chas
Two words produced together to sound like one
The syllable stressed in multi-syllabic words
Tone group
Tonic Syllable
to
To distinguish between nouns and verbs (e.g., “CON-vict” vs. “con-VICT”)
res
A question expecting a “yes” or “no” answer
Statements of certainty or completeness
Rising-falling
Stressed syllables are typically pronounced with higher pitch
“Are you going to the party?”
Both a) and b)
All of the above
All of the above
Mimicking native speaker intonation patterns through shadowing and repetition
Recording themselves speaking and comparing their pronunciation to native speakers
Practicing minimal pair exercises (e.g., ship/sheep, bit/beat)



Accent Neutralization Assessment | Tadasha (Kachnar) Kalinga- 18th November 2026  RequiredSectionEach question carries 1 mark each3.Why is accent neutralization important in corporate communication?(1 Point)To sound sophisticatedTo avoid misunderstandings in global communicationTo impress clients with vocabularyTo mimic native speakers4.Which of these is a key benefit of accent neutralization in a professional setting?(1 Point)Faster speech deliveryReduced workplace conflictImproved clarity in virtual meetingsAvoiding small talk5.In customer-facing roles, accent neutralization helps:(1 Point)Reduce call durationsBuild better rapport with clientsAvoid using technical jargonIncrease email efficiency6.Which medium is most affected by poor pronunciation in corporate communication?(1 Point)EmailsPresentationsConference callsReports7.How does accent neutralization enhance professional image?(1 Point)By hiding one's cultural backgroundBy ensuring clarity and confidence in speechBy speaking fasterBy avoiding technical terms8.Which department in an organization benefits the most from accent-neutral communication?(1 Point)Human ResourcesMarketingCustomer SupportFinance9.Accent neutralization primarily aims to:(1 Point)Remove native accents entirelyEnsure clarity across global teamsChange vocabulary usageSimplify technical jargon10.Which skill is most improved with accent neutralization in corporate meetings?(1 Point)ListeningPresenting ideas clearlyWriting notesOrganizing meetings11.Miscommunication due to heavy accents can lead to:(1 Point)Improved team dynamicsLoss of business dealsEnhanced negotiation skillsBetter cultural understanding12.What is the biggest challenge in virtual meetings due to strong accents?(1 Point)Time zone differencesMisinterpretation of key pointsPoor internet connectionLack of team bonding13.Which phonetic sound is often a barrier in corporate communication for non-native speakers?(1 Point)'th' sound (as in 'think')'z' sound (as in 'zebra')'s' sound (as in 'sun')'m' sound (as in 'man')14.The schwa sound is commonly found in:(1 Point)Technical jargonStressed syllablesUnstressed syllablesVerbs15.Which pronunciation issue can confuse clients during presentations?(1 Point)Mispronouncing product namesSpeaking too softlyOveremphasizing every wordUsing too many pauses16.What role does intonation play in corporate presentations?(1 Point)It shows angerIt conveys emotions and clarityIt speeds up speechIt reduces audience engagement17.During a client call, if your pronunciation is unclear, what is the likely outcome?(1 Point)Increased trustConfusion and dissatisfactionImproved client retentionBetter relationship building18.Which word contains a silent letter that can cause miscommunication?(1 Point)ReportKnifeDevelopProject19.In corporate speech, the correct stress on syllables ensures:(1 Point)Fast deliveryProper emphasis and clarityReduced vocabularyComplex sentence structure20.Which tool helps professionals improve pronunciation?(1 Point)Grammar textbooksIPA (International Phonetic Alphabet)Business magazinesEmail templates21.What is the purpose of minimal pairs in pronunciation training?(1 Point)To reduce sentence lengthTo highlight subtle sound differencesTo build confidenceTo learn jargon22.Which vowel sound is often mispronounced in corporate conversations?(1 Point)Short ‘i’ (as in ‘sit’)Long ‘o’ (as in ‘note’)Schwa sound (as in ‘sofa’)All of the above23.Why is active listening critical in international corporate communication?(1 Point)To write better emailsTo understand accented speechTo reduce technical errorsTo shorten meetings24.Which technique enhances both listening and speaking skills?(1 Point)Note-takingShadowingMemorizing scriptsRole-playing25.What should you do if you don’t understand someone due to their accent?(1 Point)Interrupt immediatelyAsk politely for repetitionIgnore and move onSpeak louder26.How can feedback on pronunciation be delivered in corporate settings?(1 Point)Publicly in meetingsThrough written notesPrivately and constructivelyWith humor27.Active listening requires:(1 Point)Interrupting frequentlyPatience and focusTaking detailed notesSpeaking more28.Which challenge arises in virtual meetings due to varying accents?(1 Point)Delayed responsesPoor internet connectionMisunderstanding key instructionsHigh energy bills29.How can accent issues be minimized during video conferences?(1 Point)Speak quicklyUse simple language and clear pronunciationAvoid eye contactUse long technical terms30.Which platform feature helps clarify speech in virtual meetings?(1 Point)Chatbox for clarificationsScreen sharingMuting participantsVirtual backgrounds31.Which activity is most effective for accent training?(1 Point)Watching silent filmsPracticing tongue twistersWriting summariesMemorizing scripts32.Shadowing helps improve:(1 Point)Sentence structurePronunciation and fluencyListening onlyGrammar33.Role-playing exercises in accent training are useful for:(1 Point)Improving spontaneityMemorizing phrasesIgnoring grammar rulesEnhancing stress patterns34.During team meetings, neutral accents ensure:(1 Point)Better alignment and understandingReduced meeting timeFrequent debatesIncreased silence35.What is the primary goal of accent neutralization?(1 Point)Remove all accentsEnsure clarity and understandability in speechImitate native English speakersLearn phonetic symbols36.Which sound is often mispronounced by non-native English speakers?(1 Point)/t//θ/ (th sound)/r//z/37.Which of the following is a diphthong?(1 Point)/a://i//ei//b/38.What is an accent?(1 Point)A carryover of speech sounds from your native language to your second languageA speech or language disorderA personality trait/characteristic39.Where should the tongue be when making the American /th/ sound?(1 Point)behind the teethbetween the upper teeth and the bottom lipbetween the teethLying at the bottom of the mouth40.What part of the mouth should the tongue tip touch when producing the American /r/?(1 Point)The tongue tip should tap the back of the teethThe tongue tip should not touch any part of the mouthThe tongue tip should touch the middle of the roof of the mouthThe tongue tip should be between the teeth.41.What is intonation?(1 Point)The pattern of pitch and stress in a verbal sentenceThe volume you speak at, as in: loud, quiet or normalHow well you can hear tonesWhat tone you use when speaking to others42.How important is listening to learning a new accent?(1 Point)Somewhat importantNot very importantVery importantDoesn't have anything to do with learning an accent43.In these words how do you make the final sound: eyes, his, lies, begs(1 Point)With an s like it is spelt!The final sound is a zYou leave off the final sound44.Say the following sentence with the word in red emphasized, and then choose the implied meaning from the intonation. Ginny didn't tell Chas about the car accident.(1 Point)Ginny was not the one that told, but maybe someone else told ChasGinny lied about the car accidentThat there was no car accidentGinny told some one else (not Chas) about the accident45.What is linking?(1 Point)Two words produced together to sound like oneTwo different thoughts linked togetherTwo consonants are togetherThe way words are put together in a sentence46.What is word stress?(1 Point)The stress we feel when trying to think of a wordThe syllable stressed in multi-syllabic wordsThe stressing of certain words in a sentenceThe change of pitch in a sentence47.may be defined as a stretch of speech between any two pauses.(1 Point)Tone groupTonic syllableIntonation48.A syllable that stands out from amongst the rest of the syllables because it initiates a major change in pitch direction is called.............(1 Point)Tone groupTonic SyllableStress49.Which syllable is typically stressed in the word "photography"?(1 Point)photography50.What is the primary function of word stress in English?(1 Point)To emphasize every syllable equally.To distinguish between nouns and verbs (e.g., "CON-vict" vs. "con-VICT").To ensure all words are pronounced slowly and clearly.To make speech sound more musical.51.In the word "interesting," which syllable receives the secondary stress?(1 Point)interesing52.Rising intonation at the end of a sentence typically indicates:(1 Point)A statement of fact.A question expecting a "yes" or "no" answer.A command.Surprise or disbelief.53.Falling intonation is most commonly associated with:(1 Point)Incomplete thoughts or uncertainty.Polite requests.Statements of certainty or completeness.Expressing enthusiasm or excitement.54.Which type of intonation is used to express disbelief or surprise?(1 Point)Rising-fallingFalling-risingLevelRising55.How does word stress affect intonation?(1 Point)It has no significant impact.Stressed syllables are typically pronounced with higher pitch.Stressed syllables are always pronounced with lower pitch.Stressed syllables are spoken more quickly.56.Which of the following sentences would likely have rising intonation?(1 Point)"The weather is beautiful today.""Are you going to the party?""I love pizza.""She is a talented musician."57.How can incorrect word stress affect communication?(1 Point)It can make the speaker sound unclear or even unintelligible.It can change the meaning of the word.Both a) and b)Neither a) nor b)58.Why is it important to study word stress and intonation?(1 Point)To improve pronunciation and fluency in English.To understand the nuances of spoken language.To communicate more effectively with native English speakers.All of the above.59.Which of the following is a common challenge faced by learners during accent neutralization?(1 Point)Over-pronunciation of vowels.Consistent use of native language intonation patterns.Difficulty in distinguishing between similar-sounding words.All of the above.60.How can learners overcome the challenge of transferring native language intonation patterns?(1 Point)Mimicking native speaker intonation patterns through shadowing and repetition.Focusing solely on individual sounds and ignoring intonation.Listening to music and identifying different intonation patterns.Avoiding listening to native speakers to prevent unconscious imitation.61.What strategy can help learners overcome the challenge of over-pronunciation of vowels?(1 Point)Recording themselves speaking and comparing their pronunciation to native
speakers.Exaggerating vowel sounds to ensure they are pronounced clearly.Focusing solely on consonant sounds and neglecting vowels.Avoiding listening to native speakers to prevent over-pronunciation.62.How can learners improve their ability to distinguish between similar-sounding words?(1 Point)Practicing minimal pair exercises (e.g., ship/sheep, bit/beat).Focusing on memorizing lists of confusing words.Avoiding words that are difficult to pronounce.Relying heavily on context to understand the meaning. give only correct option not explaination 