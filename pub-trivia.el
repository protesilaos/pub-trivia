;;; pub-trivia.el --- Pub trivia with multiple choice answers -*- lexical-binding: t -*-

;; Copyright (C) 2026-2027  Free Software Foundation, Inc.

;; Author: Protesilaos <info@protesilaos.com>
;; Maintainer: Protesilaos <info@protesilaos.com>
;; URL: https://github.com/protesilaos/pub-trivia
;; Version: 0.0.0
;; Package-Requires: ((emacs "28.1"))

;; This file is NOT part of GNU Emacs.

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; Pub trivia with multiple choice answers.  Invoke the `pub-trivia'
;; command to get started.  Then type 1, 2, 3, 4 to pick a choice.
;; When you go through all the questions, you will be presented with
;; the results.
;;
;; As you can obviously tell, the backronyms are: Prot Understands
;; Basic ... TRIVIA; PUB ... Trivia Randomly Inserted Verily Inspire
;; Angst.

;;; Code:

(defgroup pub-trivia nil
  "Pub trivia with multiple choice answers."
  :group 'convenience)

(defvar-local pub-trivia-all-question-data nil)
(defvar-local pub-trivia-specific-question-data nil)
(defvar-local pub-trivia-score nil)
(defvar-local pub-trivia-results nil
  "List of result plists collected during the quiz.
Each element has the form:
  ( :question STRING
    :choices LIST-OF-STRINGS
    :choice-number INTEGER
    :answer-number INTEGER )")

(defcustom pub-trivia-answer-wait-seconds 0.1
  "Seconds to display the highlighted answer before moving to the next question."
  :type 'number
  :package-version '(pub-trivia . "0.1.0"))

(defface pub-trivia-category
  '((t :inherit shadow :height 1.5))
  "Face for the category of the question.
The category is a short description, such as \"Politics\", \"Emacs\",
etc.")

(defface pub-trivia-question
  '((t :inherit error :height 2.0))
  "Face for the question.")

(defface pub-trivia-choice
  '((t :inherit bold))
  "Face for the choices.")

(defface pub-trivia-correct-answer
  '((t :inherit success))
  "Face for the correct answer.")

(defface pub-trivia-wrong-answer
  '((t :inherit error))
  "Face for a wrong answer.")

(defface pub-trivia-results-message
  '((t :height 2.0))
  "Face for the results message.")

(defface pub-trivia-results-score
  '((t :inherit warning :height 2.0))
  "Face for the results score.")

(defvar pub-trivia-data-lists
  '(pub-trivia-data-politics
    pub-trivia-data-sport
    pub-trivia-data-video-games
    pub-trivia-data-emacs
    pub-trivia-data-keyboards)
  "List of variables with questions and answers.
Each list is of the form (CATEGORY DATA).  CATEGORY is a string
describing the data.  While DATA is a plist of the form:

    ( :question STRING-QUESTION
      :choices ( STRING-OPTION-1
                 STRING-OPTION-2
                 STRING-OPTION-3
                 STRING-OPTION-4)
      :answer 2)")

(defvar pub-trivia-data-politics
  (mapcar
   (lambda (element)
     (plist-put element :category "Politics, History, and Geography"))
   '(( :question "Which is the French national anthem?"
       :choices ( "Les Hommes Qui Passent"
                  "La Marseilaise"
                  "Papaoutai"
                  "Les Trois Mousquaitieres")
       :answer 2)
     ( :question "\"Le Café Des Trois Colombes\" is..."
       :choices ( "A painting by Jean-François Millet"
                  "Auguste Rodin's favourite coffee shop"
                  "A song performed by Joe Dassin"
                  "A famous bastion of anarchism")
       :answer 3)
     ( :question "Which is the official language of Brazil?"
       :choices ( "Spanish"
                  "Brazilian"
                  "Greek"
                  "Portuguese")
       :answer 4)
     ( :question "What are the Hungarians also known as?"
       :choices ( "Magyars"
                  "Ostrogoths"
                  "Burgundians"
                  "Visigoths")
       :answer 1)
     ( :question "Where is Juan de Fuca from?"
       :choices ( "Spain"
                  "Italy"
                  "Greece"
                  "China")
       :answer 3)
     ( :question "Which is the capital of Romania?"
       :choices ( "Rome"
                  "Bucharest"
                  "Timisoara"
                  "Cluj-Napoca")
       :answer 2)
     ( :question "\"De lege lata\" refers to..."
       :choices ( "Existing law"
                  "Coffee drink"
                  "Papal encyclical"
                  "Milkshake")
       :answer 1)
     ( :question "Where is the Land of Fire?"
       :choices ( "On the equator"
                  "In the Sahara Desert"
                  "The Northern hemisphere"
                  "South America")
       :answer 4)
     ( :question "The official name of Uruguay is..."
       :choices ( "Oriental Republic of Uruguay"
                  "Republic of Uruguay"
                  "United States of Uruguay"
                  "Kingdom of East Uruguay")
       :answer 1)
     ( :question "The capital of the State of New York State is..."
       :choices ( "New York"
                  "Paris"
                  "Albany"
                  "London")
       :answer 3)
     ( :question "What is the population of Greece in rough numbers?"
       :choices ( "10 million"
                  "2 million"
                  "5 million"
                  "100 million")
       :answer 1)
     ( :question "Which is the capital of Iceland?"
       :choices ( "Stockholm"
                  "Copenhagen"
                  "Oslo"
                  "Reykjavík")
       :answer 4)
     ( :question "\"Tundra\" refers to what?"
       :choices ( "Frigid grasslands"
                  "Yogic tradition"
                  "Boreal forests"
                  "Artistic movement")
       :answer 1)
     ( :question "What do Greek Cypriots mean when they order a \"half and half\" coffee?"
       :choices ( "Half water, half milk"
                  "Half water, half ice"
                  "Half coffee, half chocolate"
                  "Half water, half vodka")
       :answer 1)
     ( :question "Café frappé is most popular in..."
       :choices ( "France"
                  "Austria"
                  "Sweden"
                  "Greece")
       :answer 4)))
  "Questions and answers about politics and culture.")

(defvar pub-trivia-data-sport
  (mapcar
   (lambda (element)
     (plist-put element :category "Sport"))
   '(( :question "Football is a sport in which players..."
       :choices ( "Hug the ball"
                  "Kick the ball"
                  "Volley the ball"
                  "Observe the ball")
       :answer 2)
     ( :question "\"Gridiron\" is used in the context of..."
       :choices ( "Types of football"
                  "Harry Potter sports"
                  "Board games"
                  "A legendary continent")
       :answer 1)
     ( :question "\"Schutzhund\" refers to..."
       :choices ( "German school"
                  "Dog sport"
                  "Medieval monster"
                  "Dog breed")
       :answer 2)
     ( :question "Which team won Euro 2004?"
       :choices ( "England"
                  "Czechia"
                  "Portugal"
                  "Greece")
       :answer 4)
     ( :question "Where is a \"centre half\" positioned in football?"
       :choices ( "In defence"
                  "In the middle of the pitch"
                  "Between the goal posts"
                  "In the half spaces between attackers")
       :answer 1)
     ( :question "Which group of tourists took Euro 1992 by storm?"
       :choices ( "English"
                  "Irish"
                  "Danish"
                  "German")
       :answer 3)
     ( :question "The \"panenka\" in football is what exactly?"
       :choices ( "An offensive manoeuvre that leads to a goal"
                  "Defence tactics to frustrate opponents"
                  "Technique to shoot a penalty"
                  "A super-effective dribbling move")
       :answer 3)))
  "Questions and answers about sport.")

(defvar pub-trivia-data-video-games
  (mapcar
   (lambda (element)
     (plist-put element :category "Video Games"))
   '(( :question "\"The Legend of Zelda: Link's Awakening\" was originally released on the..."
       :choices ( "Super Nintendo Entertainment System"
                  "Nintendo Gamecube"
                  "Nintendo Gameboy"
                  "Nintendo Wii")
      :answer 3)
     ( :question "The protagonist in the Metroid series is..."
       :choices ( "Metroid"
                  "Samus"
                  "Luigi"
                  "Zelda")
       :answer 2)
     ( :question "In Tales of Symphonia you mostly..."
       :choices ( "compose music"
                  "read stories"
                  "think of Tales of Berseria"
                  "save the world")
       :answer 4)
     ( :question "In StarCraft players..."
       :choices ( "mostly fend off Zerglings"
                  "explore the universe"
                  "wonder where is Prince Arthas"
                  "read the stars")
       :answer 1)
     ( :question "What is the name of Super Mario's brother?"
       :choices ( "Wario"
                  "Silvio"
                  "Luigi"
                  "Carlo")
       :answer 3)
     ( :question "In StarCraft players..."
       :choices ( "mostly fend off Zerglings"
                  "explore the universe"
                  "wonder where is Prince Arthas"
                  "read the stars")
       :answer 1)))
  "Questions and answers about video games.")

(defvar pub-trivia-data-emacs
  (mapcar
   (lambda (element)
     (plist-put element :category "Emacs"))
   '(( :question "What to check when window placement make no sense?"
       :choices ( "display-buffer-alist"
                  "doctor"
                  "report-emacs-bug"
                  "set-window-configuration")
       :answer 1)
     ( :question "Default keybinding to get previous minibuffer value?"
       :choices ( "C-p"
                  "C-x p"
                  "M-p"
                  "C-M-p")
       :answer 3)
     ( :question "How many original themes has Protesilaos developed?"
       :choices ( "Less than 10"
                  "More than 40"
                  "All the modus-themes"
                  "About 20")
       :answer 2)
     ( :question "Default keybinding to read echo area messages?"
       :choices ( "C-h m"
                  "C-h r"
                  "C-h a"
                  "C-h e")
       :answer 4)
     ( :question "Which command is bound to \"C-x 4 c\" by default?"
       :choices ( "clone-indirect-buffer-other-window"
                  "copy-file"
                  "copy-matching-lines"
                  "copy-to-buffer")
       :answer 1)
     ( :question "Command to delete matching lines?"
       :choices ( "occur"
                  "flush-lines"
                  "keep-lines"
                  "consult-focus-lines")
       :answer 2)
     ( :question "With orderless you..."
       :choices ( "Embrace the disorderly life"
                  "Speed up isearch-forward-regexp"
                  "Extend the completion-styles"
                  "Affect the completion-metadata" )
       :answer 3)))
  "Questions and answers about Emacs.")

(defvar pub-trivia-data-keyboards
  (mapcar
   (lambda (element)
     (plist-put element :category "Mechanical keyboards"))
   '(( :question "In the mechanical keyboard community, \"Alice\" is..."
       :choices ( "Famous influencer"
                  "Keyboard layout"
                  "Switch manufacture"
                  "Keycap designer")
       :answer 2)
     ( :question "What material produces the deepest sound, other things being constant?"
       :choices ( "Nylon"
                  "Polyoxymethylene (POM)"
                  "Polycarbonate (PC)"
                  "Carbon fibre")
       :answer 1)
     ( :question "What does \"clacky\" refer to?"
       :choices ( "Whimsical keyboard layout"
                  "The actuation mechanism of a switch"
                  "High-pitched sound"
                  "Expensive keycap sets")
       :answer 3)
     ( :question "The Cherry keycap profile has..."
       :choices ( "Conic top"
                  "Spherical top"
                  "Flat top"
                  "Cylindrical top")
       :answer 4)
     ( :question "\"Thock\" is a keyboard's..."
       :choices ( "Mechanism under the keycaps"
                  "The part that connects switches to the board"
                  "Piece of plastic for wireless communication"
                  "Sound profile")
       :answer 4)
     ( :question "The Cherry MX Red is a famous..."
       :choices ( "Linear switch"
                  "Tactile switch"
                  "Clicky switch"
                  "Silent switch")
       :answer 1)
     ( :question "The OEM keycap profile is closer to..."
       :choices ( "XDA"
                  "MOA"
                  "MTNU"
                  "Cherry")
       :answer 4)
     ( :question "You use the Kailh Box Blue Navy switches when..."
       :choices ( "You want your colleagues to know you are busy"
                  "You blend in with the decor at the office"
                  "You love a subtle touch to the key press"
                  "You want the entire place to be quiet")
       :answer 1)))
  "Questions and answers about mechanical keyboards.")

(defun pub-trivia-validate-answer (choice-number answer-number)
  "Return non-nil if the answer is correct and collect the results.
CHOICE-NUMBER is the index of the user's selection.  ANSWER-NUMBER is
the index of the correct answer.  Both are zero-based.

Add to `pub-trivia-score' and `pub-trivia-results'."
  (let* ((correct (= choice-number answer-number))
         (result (list :question    (plist-get pub-trivia-specific-question-data :question)
                       :choices     (plist-get pub-trivia-specific-question-data :choices)
                       :choice-number choice-number
                       :answer-number answer-number)))
    (push correct pub-trivia-score)
    (push result pub-trivia-results)
    correct))

(defun pub-trivia--get-face (selected correct)
  "Return the appropriate face depending on SELECTED and CORRECT."
  (cond
   ((and selected correct)
    'pub-trivia-correct-answer)
   (selected
    'pub-trivia-wrong-answer)
   (t
    'pub-trivia-choice)))

(defun pub-trivia--redisplay-with-highlight (choice-number answer-number)
  "Temporarily highlight the CHOICE-NUMBER.
If CHOICE-NUMBER is the ANSWER-NUMBER, then `pub-trivia-correct-answer'
else `pub-trivia-wrong-answer'."
  (let* ((data pub-trivia-specific-question-data)
         (category (plist-get data :category))
         (question (plist-get data :question))
         (choices (plist-get data :choices))
         (correct (= choice-number answer-number))
         (buffer (get-buffer "*pub-trivia*")))
    (with-current-buffer buffer
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (propertize category 'face 'pub-trivia-category))
        (insert "\n")
        (insert (propertize question 'face 'pub-trivia-question))
        (insert "\n\n")
        (let ((number 0))
          (dolist (choice choices)
            (let* ((selected (= number choice-number))
                   (face (pub-trivia--get-face selected correct)))
              (insert (format "%s. %s"
                              (+ number 1)
                              (propertize choice 'face face)))
              (insert "\n"))
            (setq number (+ number 1))))))))

(defun pub-trivia-pick-next-question ()
  "Pick the next question among `pub-trivia-all-question-data'."
  (if-let* ((_ pub-trivia-all-question-data)
            (question (seq-random-elt pub-trivia-all-question-data)))
      (progn
        (setq-local pub-trivia-all-question-data (delete question pub-trivia-all-question-data))
        (pub-trivia--prepare-quiz-buffer question pub-trivia-all-question-data))
    (pub-trivia--prepare-results-buffer pub-trivia-score pub-trivia-results)
    (kill-buffer (get-buffer "*pub-trivia*"))))

(defmacro pub-trivia-define-choice-command (number)
  "Define command to choose NUMBER choice."
  `(defun ,(intern (format "pub-trivia-choose-%s" number)) ()
     ,(format "Choose option %s." number)
     (interactive)
     (if-let* ((data pub-trivia-specific-question-data)
               (choices (plist-get data :choices))
               (choice-number ,(- number 1))
               (answer-number (- (plist-get data :answer) 1)))
         (let ((buffer (current-buffer)))
           (pub-trivia-validate-answer choice-number answer-number)
           (pub-trivia--redisplay-with-highlight choice-number answer-number)
           (setq-local pub-trivia-specific-question-data nil)
           (run-with-timer pub-trivia-answer-wait-seconds nil
                           (lambda ()
                             (when (buffer-live-p buffer)
                               (with-current-buffer buffer
                                 (pub-trivia-pick-next-question))))))
       (error "The data is wrong: `%S'" pub-trivia-specific-question-data))))

(pub-trivia-define-choice-command 1)
(pub-trivia-define-choice-command 2)
(pub-trivia-define-choice-command 3)
(pub-trivia-define-choice-command 4)

(defvar pub-trivia-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "1") #'pub-trivia-choose-1)
    (define-key map (kbd "2") #'pub-trivia-choose-2)
    (define-key map (kbd "3") #'pub-trivia-choose-3)
    (define-key map (kbd "4") #'pub-trivia-choose-4)
    map)
  "Keymap for `pub-trivia-mode'.")

(define-derived-mode pub-trivia-mode special-mode "Pub Trivia"
  "Major mode for pub trivia.")

(defcustom pub-trivia-display-buffer-action-alist
  '((display-buffer-reuse-mode-window display-buffer-full-frame)
    (mode . (pub-trivia-mode))
    (body-function . select-window))
  "The `display-buffer' action alist for `pub-trivia' buffers."
  :risky t
  :type `(choice
          (alist :key-type
                 (choice :tag "Condition"
                         regexp
                         (function :tag "Matcher function"))
                 :value-type ,display-buffer--action-custom-type)
          (function :tag "Custom function to return an action alist"))
  :package-version '(pub-trivia . "0.1.0"))

;; TODO 2026-11-11: Have a `header-line-format' that shows the
;; progress.  For example, 3/10 if you are on the third question out
;; of ten.
;;
;; TODO 2026-11-11: In the header line also have a hint to type 1-4
;; for the choice.
(defun pub-trivia--prepare-quiz-buffer (question-data all-data)
  "Prepare buffer to display QUESTION-DATA and keep track of ALL-DATA.
QUESTION-DATA is an element of `pub-trivia-data-lists' and has the form
documented therein."
  (let* ((buffer (get-buffer-create "*pub-trivia*"))
         (category (plist-get question-data :category))
         (question (plist-get question-data :question))
         (choices (plist-get question-data :choices)))
    (with-current-buffer buffer
      (unless (eq major-mode 'pub-trivia-mode)
        (setq-local pub-trivia-score nil)
        (setq-local pub-trivia-results nil)
        (pub-trivia-mode))
      (unless pub-trivia-all-question-data
        (setq-local pub-trivia-all-question-data all-data))
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (propertize category 'face 'pub-trivia-category))
        (insert "\n")
        (insert (propertize question 'face 'pub-trivia-question))
        (insert "\n\n")
        (let ((number 1))
          (dolist (choice choices)
            (insert (format
                     "%s. %s"
                     number
                     (propertize choice 'face 'pub-trivia-choice)))
            (insert "\n")
            (setq number (+ number 1)))
          (setq-local pub-trivia-specific-question-data question-data))))
    (display-buffer buffer pub-trivia-display-buffer-action-alist)))

(defun pub-trivia--calculate-score (score)
  "Calculate the SCORE.
SCORE is a list of nil and non-nil values, representing the user's false
and correct choices, respectively.

Return a plist with :ratio and :percentage."
  (let* ((total (length score))
         (number-of-correct (length (seq-filter #'identity score)))
         (percentage (if (zerop total)
                         0
                       (round (* 100.0 (/ (float number-of-correct) total))))))
    (list :ratio (format "%s/%s" number-of-correct total) :percentage percentage)))

(defun pub-trivia--prepare-results-buffer (score results)
  "Prepare and display the results buffer.
SCORE is the list of nil and non-nil values representing the user's
false and correct choices, respectively.  RESULTS is the list of result
plists collected by `pub-trivia-validate-answer'."
  (let* ((buffer (get-buffer-create "*pub-trivia-results*"))
         (calculated (pub-trivia--calculate-score score))
         (ratio (plist-get calculated :ratio))
         (percentage (plist-get calculated :percentage)))
    (with-current-buffer buffer
      (unless (eq major-mode 'pub-trivia-mode)
        (pub-trivia-mode))
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (format
                 (propertize "Your score is %s (%s%%)" 'face 'pub-trivia-results-message)
                 (propertize ratio 'face 'pub-trivia-results-score)
                 (propertize (number-to-string percentage) 'face 'pub-trivia-results-score)))
        (insert "\n\n")
        (dolist (result (reverse results))
          (let* ((question (plist-get result :question))
                 (choices (plist-get result :choices))
                 (choice-number (plist-get result :choice-number))
                 (answer-number (plist-get result :answer-number))
                 (correct (= choice-number answer-number)))
            (insert (propertize question 'face 'pub-trivia-question))
            (insert "\n")
            (let ((number 0))
              (dolist (choice choices)
                (let* ((selected (= number choice-number))
                       (face (pub-trivia--get-face selected correct)))
                  (insert (format "%s. %s" (1+ number) (propertize choice 'face face)))
                  (insert "\n"))
                (setq number (+ number 1))))
            (insert "\n")))))
    (display-buffer buffer pub-trivia-display-buffer-action-alist)))

(defvar pub-trivia-number-of-questions-prompt-history nil
  "Minibuffer history for `pub-trivia-number-of-questions-prompt'.")

(defun pub-trivia-number-of-questions-prompt ()
  "Prompt for a number of `pub-trivia' questions."
  (let ((default (car pub-trivia-number-of-questions-prompt-history)))
    (completing-read
     (format-prompt "Number of questions?" default)
     '("5" "10" "15" "20")
     nil nil nil 'pub-trivia-number-of-questions-prompt-history default)))

;; Copy of `denote-sort-random'.
(defun pub-trivia-sort-random (elements)
  "Shuffle ELEMENTS of list randomly."
  (let* ((elements (copy-sequence elements))
         (shuffled-list nil))
    (while elements
      (let* ((list-length (length elements))
             (element (nth (random list-length) elements)))
        (setq elements (delq element elements))
        (push element shuffled-list)))
    shuffled-list))

(defun pub-trivia-get-questions (number-of-questions)
  "Return list with NUMBER-OF-QUESTIONS from `pub-trivia-data-lists'."
  (let* ((all-questions-choices (apply #'append (mapcar #'symbol-value pub-trivia-data-lists)))
         (all-sorted (pub-trivia-sort-random all-questions-choices))
         (result nil))
    (while (length< result number-of-questions)
      (push (pop all-sorted) result))
    result))

;;;###autoload
(defun pub-trivia (number-of-questions)
  "Start a pub trivia buffer for NUMBER-OF-QUESTIONS."
  (interactive
   (list
    (if-let* ((string (pub-trivia-number-of-questions-prompt))
              (number (string-to-number string)))
        number
      (error "Pick a number"))))
  (if-let* ((all-questions-choices (pub-trivia-get-questions number-of-questions))
            (initial-question (seq-random-elt all-questions-choices))
            (all-minus-initial (delete initial-question all-questions-choices)))
      (pub-trivia--prepare-quiz-buffer initial-question all-minus-initial)
    (error "Could not get questions from `pub-trivia-data-lists'")))

(provide 'pub-trivia)
;;; pub-trivia.el ends here
