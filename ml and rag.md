
ml model complete flow ==========================================

problem definition
data collection 
deata validation
data preprocessing
eda 
feature engineering 
data spliting train data test data validation data 
model selection 
model training 
model evaluation 
saved the model 
deployment model 

========================================================
ml=harm model HistGradientBoostingClassifier
====================================================

In our BreachWatch AI project, we used HistGradientBoostingClassifier for the Harm Classification Model to predict whether a security incident poses a high risk to individuals.

Our dataset contains approximately 29,715 cleaned training records and 37 input features, including numerical, categorical and Boolean features.

We selected HistGradientBoostingClassifier because our data is structured tabular data, and the algorithm can learn complex nonlinear relationships and feature interactions.

It uses histogram-based binning, which makes split finding computationally efficient. It also supports native categorical features and missing-value handling.

The model uses 300 boosting iterations, a learning rate of 0.06, L2 regularization of 1.0 and random_state 42.

During training, each new decision tree tries to correct the remaining prediction errors of the previous ensemble using gradient-based optimization.

The model predicts the probability of an incident being high risk. We then convert this probability into HIGH, MEDIUM and LOW risk bands using configured thresholds.

We evaluated the model on a separate unseen evaluation dataset. It achieved a ROC-AUC score of 0.885 and an accuracy of approximately 84.55%.

We chose ROC-AUC as our primary evaluation metric because our dataset is imbalanced, with approximately 20% high-risk and 80% non-high-risk incidents. Accuracy alone could give misleading results.

Finally, we saved the complete preprocessing and model pipeline using Joblib, so the same transformations are applied when predicting new live incidents.

=====================
Our Harm Model is a binary classification model. It predicts whether an incident is high risk or not high risk. However, instead of directly using the predict() method, we use predict_proba() to obtain the probability of the positive class, which is class 1.

Then, we apply threshold-based business logic in Python. If the probability is greater than or equal to 0.60, we classify it as HIGH. If it is between 0.30 and 0.60, we classify it as MEDIUM. Otherwise, it is classified as LOW.

So, the ML model predicts the probability, and our application logic converts that probability into three risk bands."
=====================
Tree        = small set of yes/no questions
Boosting    = trees built one after another, each fixing earlier errors
Gradient    = the measured direction of the error
Learning rate 0.06 = take small steps
300 trees   = 300 small corrections
Sigmoid     = total score → probability (0 to 1)
Hist        = bin numbers into ≤255 ranges for speed
Bands       = code turns probability into HIGH / MEDIUM / LOW
random_state	42	Gives the same result on every run.
TPR (True Positive Rate, same as Recall)	TP / (TP + FN) Asli high-risk incidents mein se kitne pakde
FPR (False Positive Rate)	FP / (FP + TN)  Asli safe incidents mein se kitno ko galti se HIGH bola

=======================================================================================
effort model HistGradientBoostingRegressor
============================================
It supports histogram-based learning

Instead of checking every possible numerical split, the algorithm groups numerical values into bins. This makes finding decision-tree splits more efficient. In our BreachWatch AI project, we use a HistGradientBoostingRegressor for the Effort Model. Its main purpose is to estimate how many analyst hours will be required to investigate and contain a security incident. We use regression because our target variable is numerical analyst hours. First, we prepare the numerical and categorical incident features using our feature preparation pipeline. Then, we apply a logarithmic transformation to the target hours using TransformedTargetRegressor. We use HistGradientBoostingRegressor with 400 maximum iterations and a learning rate of 0.06. The model learns patterns from historical incidents by building decision trees sequentially, where each new tree tries to improve the previous predictions. After prediction, the exponential transformation converts the predicted values back into actual analyst hours. Finally, we evaluate the model using R² score, MAE, generalisation gap, and baseline MAE. The final output is an estimated number of analyst hours that helps the security team plan investigation resources.   

bins matlab range hota hai binsssssssssssssssssssssssssssssssssssssssssssssssssssssssssss
HistGradientBoostingRegressor histogram-based learning use karta hai. Is algorithm ka default max_bins 255 hai.


R² Score
Model actual variation ko kitna explain karta hai

: What are bins in HistGradientBoostingRegressor?

"Bins are groups or ranges into which the algorithm places numerical feature values. Instead of checking every individual value for possible decision-tree splits, it uses histogram-based grouping. This makes the split-search process more efficient. Our model uses a maximum of 255 bins by default."

Q: What is R² score?

"R², also called the coefficient of determination, is a regression evaluation metric. It tells us how much of the variation in the actual target values is explained by our model. In our Effort Model, it measures how well the model explains variations in analyst hours. A score of 1 represents perfect predictions, 0 means performance equivalent to predicting the evaluation average, and a negative score means the model performs worse than that baseline."

Q: Why do you use both R² and MAE?

"R² tells us how well the model explains variation in analyst effort, while MAE tells us the average prediction error in hours. We use both to understand the model's performance more clearly."

"Yes, both our Harm Model and Effort Model use histogram-based learning because both use HistGradientBoosting algorithms. Binning helps group numerical feature values and makes the decision-tree split-search process more efficient. The difference is that the Harm Model performs classification, whereas the Effort Model performs regression."

Remember: The default max_bins parameter is 255 in both algorithms. This is the maximum number of bins, not necessarily the exact number used for every feature.

Question: What is histogram-based learning?

Answer:

"Histogram-based learning is a technique used in HistGradientBoosting algorithms. It groups numerical feature values into bins and uses these bins to find the best decision-tree splits efficiently. Instead of checking every individual numerical value, the algorithm works with histogram-based groups. This helps improve training efficiency, especially with larger datasets. We use this technique in both our Harm Model and Effort Model."

5. Three important terms yaad rakho
Histogram: Shows how numerical values are distributed across ranges.

Bins: Groups or ranges into which numerical values are divided.

Histogram learning: Uses these groups to search for efficient decision-tree splits.

Residual = Actual − Predicted
Plain English
R2 R square =================
Hours mein jitna variation (upar-neeche hona) hai, model us ka kitna hissa samjha paaya.
Log(hours) ka matlab hai model ko asli ghanton ki jagah unke logarithm par train karna. MAE ka matlab hai ki model average mein kitne ghante galat hota hai. BreachWatch ke Effort model mein dono ka kaam neeche samjhaya hai.

We train the Effort model on log(hours) because containment time is heavily right-skewed, from 0.5 to 160 hours. Log compresses the extreme cases, and exp() converts predictions back to real, always-positive hours. We measure the error with MAE, the average absolute error in hours. Our MAE is about 5 hours, compared with 11.7 hours for a simple average baseline.

==========================================================================
attack nlp model
================================================================

Attack category========================Simple meaning
Phishing and credential compromise=====Fake messages or websites used to steal login details
Ransomware=============================Malware that encrypts files or systems and demands payment
Other malware==========================Other types of malicious software
Misdirected disclosure==================Information sent or disclosed to the wrong person
Lost or stolen device===================A laptop, phone, or other device is lost or stolen
Insider misuse==========================An employee or insider misuses their access
Cloud misconfiguration==================Incorrect cloud settings expose data or systems
Denial of service=======================An attack that makes a service unavailable

Attack type
Number of notes

Phishing and credentials=============7,775
Misdirected disclosure===============4,679
Cloud misconfiguration===============4,219
Other malware========================3,708
Lost or stolen device=================3,483
Denial of service=====================3,205
Ransomware============================2,672
Insider misuse=========================2,664

============================================
linear svc model explanation====================
The classifier selects the class with the highest score. Your project uses the one-vs-rest approach.
--------------------
Understanding C=0.5================================
LinearSVC(C=0.5)
C is the regularization parameter that controls the trade-off between training errors and the size of the classification margin.

A larger C penalizes training mistakes more strongly.
A smaller C allows more training mistakes in exchange for stronger regularization and a wider, smoother margin.

Your project uses C=0.5, which is lower than the scikit-learn default of 1.0.
The project guide describes this as allowing some training mistakes to encourage better generalisation.

Understanding class_weight="balanced"---------------------------------------------
This is especially important for your dataset.
Your attack categories do not have equal numbers of notes.
Phishing has almost three times as many notes as insider misuse.
This is called class imbalance.
If we do not handle imbalance, the model may pay more attention to the categories with more training examples.
We use:
class_weight="balanced"
This automatically gives higher weights to classes with fewer examples and lower weights to classes with more examples.
-------------------------------------------
A. TF – Term Frequency
TF measures how frequently a word appears in a particular document.

B. IDF – Inverse Document Frequency
IDF measures how rare or common a word is across all the notes.

Word N-grams means the model considers individual words and combinations of two consecutive words.
Why do we use bigrams?
Because sometimes two words together provide more meaning than one word alone.

ngram_range=(1,2)
Uses one-word and two-word combinations

min_df=2
Keeps a word or word combination if it appears in at least 2 training notes

Character N-grams work differently from word N-grams.
Instead of considering complete words, they consider small groups of characters.

These words share many character patterns. Character N-grams can help the model recognize their similarity even when the words are not exactly the same.


Q6. Why did you use class_weight="balanced"?
Our dataset has an unequal number of notes across attack categories. Balanced class weights give more importance to minority classes so they are not ignored during training.

Q7. What is the meaning of C=0.5?
C controls the trade-off between training errors and regularization. A lower value gives stronger regularization. We use 0.5 to encourage a smoother decision boundary and better generalisation

Q8. Why did you use Macro F1 instead of Accuracy?
Because our dataset is imbalanced. Accuracy can hide poor performance on minority classes, whereas Macro F1 gives equal importance to every attack category.

Q10. What is the generalisation gap?
It is the difference between training Macro F1 and evaluation Macro F1. In our project, it is 0.033, suggesting a relatively small performance difference between training and unseen evaluation notes.

Q11. Does LinearSVC give probability?\
No, LinearSVC does not provide probability estimates through predict_proba() by default. It provides class predictions and decision scores. In our live workflow, agreement share across multiple notes is used to show how consistently the notes identify the same attack type.

We selected TF-IDF with LinearSVC because our input consists of short, structured analyst notes, and we need to classify them into eight attack categories. TF-IDF converts the notes into high-dimensional sparse numerical features, and LinearSVC is effective for learning classification boundaries from this type of data. We also use word and character features to capture both meaningful phrases and spelling variations. We cannot claim it outperformed every alternative because our project documentation does not record a complete comparative benchmark."

In our BreachWatch AI project, we developed an NLP-based Attack Model to identify the type of security attack described in an analyst's incident note. We treat this as an eight-class text classification problem. We use only the note_text column as input and attack_type as the target. For the algorithm, we selected TF-IDF with word and character N-grams, followed by LinearSVC. First, TF-IDF converts the text into numerical features. We use word N-grams to capture individual words and two-word combinations, and character N-grams to capture smaller text patterns, including spelling variations. We combine both feature sets using FeatureUnion. Then LinearSVC learns the decision boundaries to classify notes into eight attack categories. We use class_weight='balanced' because the number of notes is different across attack categories. We also use C=0.5 to apply stronger regularization. We split our 32,405 cleaned notes into 80% training data and 20% evaluation data using stratified splitting. For evaluation, we use Macro F1 as our main metric because it gives equal importance to all eight attack categories. Our evaluation Macro F1 is 0.881, accuracy is 0.886, and generalisation gap is 0.033. Every attack category has an F1 score of at least 0.84. Finally, the trained model is used by our prediction tools to classify new analyst notes. When multiple notes are available, the system uses the majority prediction and calculates an agreement share. This helps BreachWatch AI identify the attack type and select the relevant response playbook.

16. Best interview answer – explain the complete Attack Model
This is the answer you can speak when someone asks:

"Explain your Attack NLP Model. Why and how did you implement it?"

"In our BreachWatch AI project, we developed an NLP-based Attack Model to identify the type of security attack described in an analyst's incident note.

We treat this as an eight-class text classification problem. We use only the note_text column as input and attack_type as the target.

For the algorithm, we selected TF-IDF with word and character N-grams, followed by LinearSVC.

First, TF-IDF converts the text into numerical features. We use word N-grams to capture individual words and two-word combinations, and character N-grams to capture smaller text patterns, including spelling variations.

We combine both feature sets using FeatureUnion. Then LinearSVC learns the decision boundaries to classify notes into eight attack categories.

We use class_weight='balanced' because the number of notes is different across attack categories. We also use C=0.5 to apply stronger regularization.

We split our 32,405 cleaned notes into 80% training data and 20% evaluation data using stratified splitting.

For evaluation, we use Macro F1 as our main metric because it gives equal importance to all eight attack categories. Our evaluation Macro F1 is 0.881, accuracy is 0.886, and generalisation gap is 0.033. Every attack category has an F1 score of at least 0.84.

Finally, the trained model is used by our prediction tools to classify new analyst notes. When multiple notes are available, the system uses the majority prediction and calculates an agreement share.

This helps BreachWatch AI identify the attack type and select the relevant response playbook."

Copy interview answer



========================================================================================
RAG
===========================================================


Data Sources
(PDF, Word, Website, Database, API)
          ↓
Document Loader
          ↓
Cleaning / Preprocessing
          ↓
Chunking
          ↓
Embedding Model
          ↓
Vector Database
          ↓
Stored Knowledge Base


                 ONLINE / QUERY PIPELINE

User Question
     ↓
Query Preprocessing / Rewriting
     ↓
Query Embedding
     ↓
Retriever
     ↓
Vector DB / Keyword Search
     ↓
Top-K Relevant Chunks
     ↓
Optional Reranker
     ↓
Prompt Construction
(User Query + Retrieved Context)
     ↓
LLM
     ↓
Guardrails / Validation
     ↓
Final Answer + Citations (citation tells the user where the information in the generated answer came from.)


Part 2 — Indexing, Step 1: Loading the PDFs
(knowledge/pdf_extraction.py

Reporting procedures 3 Procedure-01 (EU), Procedure-02 (Significant), Procedure-03 (India)
Policies and
standards
4 Company rules and standards
Playbooks 8 One per attack type, e.g. Playbook-Ransomware.pdf,
Playbook-Phishing-And-Credential-Compromise.pdf
Casebook 1 Past-Incidents-Casebook.pdf — indexed, but excluded from the cha

Indexing, Step 2: Cleaning and splitting into sections
(knowledge/chunk_splitting.py

Remove the repeating page header.
 Tidy whitespace.
 Find headings. SECTION_HEADING_PATTERN 
Accept only headings that run in order. _section_starts 
 Result: a list of {document_name, section_text}. In the real run: 16 documents → 126 sections.

What a chunk is
A chunk (also called a passage) is a small piece of text that is stored and searched on its own.
CHUNK_SIZE_CHARACTERS    700
CHUNK_OVERLAP_CHARACTERS 120
126 sections → 143 passages.

What an embedding is
An embedding is a list of numbers (a vector) that represents the meaning of a piece of text. Texts
with similar meaning get vectors that point in similar directions, even if they use different words

What ChromaDB is
ChromaDB is a vector database: it stores each passage together with its vector and its metadata,
and can quickly find the passages whose vectors are closest to a question's vector. vector_index.py is
the only module that talks to it
 Cosine distance: the collection is created with metadata={"hnsw:space": "cosine"}. HNSW is
the fast nearest-neighbour index ChromaDB uses; cosine is how "closeness" is measured.
Batches of 500: passages are added 500 at a time (_BATCH_SIZE) to keep memory use steady.

we are using cosine distance and distance at max 0.6 

PROCEDURE_RESULT_COUNT=3=================config.py====489 line
PLAYBOOK_RESULT_COUNT
RETRIEVAL_RESULT_COUNT

"It may look like 12 passages in the JSON, but there are actually only six unique RAG passages. Two procedures apply to this incident, Procedure 02 and Procedure 03. Our procedure retrieval uses Top-K equal to 3, and each search is filtered to that procedure's own PDF. So we retrieve three passages from Procedure 02 and three from Procedure 03, giving six unique passages. The duties.passages field then combines those same six passages into one list for convenience, which is why they appear a second time in the JSON. RAG retrieves the rule from those passages, while Python performs the actual deadline calculation."

RAG finds the rule; code does the maths. This split means the legal numbers are always traceable
to a PDF sentence and are calculated exactly, never guessed by an AI

Query phase, Step 4: RAG in the response chat
(chat/response_assistant.py)
grounding gate
the document answer is given only if the type is PROCEDURE, REGULATION or CUSTOMER
ADVICE and the closest distance is ≤ 0.6 (CHAT_MAX_RELEVANCE_DISTANCE). Otherwise the
standard refusal is returned.

One Gemini
call
The model returns QUESTION TYPE, INCIDENT REFERENCE and ANSWER. Gemini settings:
temperature 0.2, max 900 output tokens.
2. Memory
conversation_memory reads the user's last 3 chat turns (CHAT_HISTORY_TURN_LIMIT) from the
database.

RAG Find relevant passages in your own documents, then answer or extract only from them.
Chunk / passage =A small piece of a document stored and searched on its own.
Chunk size =The maximum length of a passage (700 characters here).
Chunk overlap =Text repeated between neighbouring passages so boundary sentences keep their context
(120 characters).
Embedding ==A list of numbers that represents the meaning of a text (384 numbers here).
Vector database== A database that stores vectors and finds the nearest ones quickly (ChromaDB).
Cosine distance== How different two meanings are: 0 = same, larger = less related.
HNSW ==The fast approximate nearest-neighbour index ChromaDB uses to search vectors.
Top-K ==How many nearest passages a search returns (3 or 4 here).
Metadata filter ==A rule that limits which documents a search may use ($eq, $nin).
Grounding ==Making sure an answer is based only on retrieved passages.
Hallucination ==An AI stating something confidently that is not true or not in the sources.
Relevance threshold ==The maximum allowed distance before the chat refuses (0.6).
Indexing vs query
phase
Building the store once vs searching it for every question

Interview answer: In BreachWatch, RAG makes every legal rule come from the company's own
documents. At indexing time we read the 16 PDFs with pypdf, remove the page headers, split them at
numbered headings into 126 sections, and cut those into 143 sentence-whole passages of about 700
characters with 120 characters of overlap. Each passage is embedded with all-MiniLM-L6-v2 into 384
numbers and stored in a persistent ChromaDB collection using cosine distance, with the document
name as metadata. At query time, procedure deadlines are searched only inside that procedure's own
PDF with a top-3 filtered search, and fixed patterns read the hours and clock start, so code — not the AI
— calculates the deadlines. The chat searches twice with top-4, excludes the casebook, makes one
Gemini call that must answer only from the passages, and refuses if the closest passage is farther than
0.6

----------------------------------------------------------------
Session token has no automatic expiry
 It remains valid until logout or another login replaces it.

SQLite is used as the application database
 Good for this project, but not ideal for high-concurrency production systems.

ML models are trained on historical/static data
 New attack patterns may cause model drift over time.


------------------------------------------------------------------

Add session expiry
 Add a 30–60 minute token expiry and token rotation.

Move to a production database
 Replace SQLite with PostgreSQL or Azure SQL for scalability and concurrency.

Add ML monitoring and retraining
 Monitor Harm, Effort and Attack model drift and retrain when performance drops.





