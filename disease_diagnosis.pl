
% =====================================================
% PROLOG DISEASE DIAGNOSIS SYSTEM
% Diseases: Malaria and Influenza
% =====================================================


% 1. DISEASES

disease(malaria).
disease(influenza).


% 2. DISEASE SYMPTOMS AND CERTAINTY FACTORS

% Malaria
disease_symptom(malaria, fever, 0.9).
disease_symptom(malaria, headache, 0.8).
disease_symptom(malaria, chills, 0.9).
disease_symptom(malaria, sweating, 0.8).
disease_symptom(malaria, nausea, 0.7).

% Influenza
disease_symptom(influenza, fever, 0.8).
disease_symptom(influenza, headache, 0.7).
disease_symptom(influenza, body_aches, 0.9).
disease_symptom(influenza, cough, 0.9).
disease_symptom(influenza, sore_throat, 0.8).


% 3. APPROACH ONE: ALL SYMPTOMS MUST BE PRESENT

all_disease_symptoms(Disease, Symptoms) :-
    findall(Symptom,
            disease_symptom(Disease, Symptom, _),
            Symptoms).

% Base case
check_all_symptoms([], _).

% Recursive case
check_all_symptoms([Symptom|Rest], PatientSymptoms) :-
    member(Symptom, PatientSymptoms),
    check_all_symptoms(Rest, PatientSymptoms).

% Diagnosis using all symptoms
diagnose_all(Disease, PatientSymptoms) :-
    all_disease_symptoms(Disease, RequiredSymptoms),
    check_all_symptoms(RequiredSymptoms, PatientSymptoms).


% 4. APPROACH TWO: ENOUGH SYMPTOMS (AT LEAST THREE)

% Base case
count_matches([], _, 0).

% Recursive case: symptom is present
count_matches([Symptom|Rest], PatientSymptoms, Count) :-
    member(Symptom, PatientSymptoms),
    count_matches(Rest, PatientSymptoms, Remaining),
    Count is Remaining + 1.

% Recursive case: symptom is absent
count_matches([Symptom|Rest], PatientSymptoms, Count) :-
    \+ member(Symptom, PatientSymptoms),
    count_matches(Rest, PatientSymptoms, Count).

% Count matching symptoms
matching_symptoms(Disease, PatientSymptoms, Count) :-
    all_disease_symptoms(Disease, RequiredSymptoms),
    count_matches(RequiredSymptoms, PatientSymptoms, Count).

% Diagnosis if at least three symptoms match
diagnose_enough(Disease, PatientSymptoms) :-
    matching_symptoms(Disease, PatientSymptoms, Count),
    Count >= 3.


% 5. INTERACTIVE SYMPTOM COLLECTION

symptom_list([
    fever,
    headache,
    chills,
    sweating,
    nausea,
    body_aches,
    cough,
    sore_throat
]).

% Base case
ask_symptoms([], []).

% Ask the user about each symptom
ask_symptoms([Symptom|Rest], PatientSymptoms) :-
    repeat,
    format('Do you have ~w? Enter yes or no: ', [Symptom]),
    read(Answer),
    ( Answer == yes ->
        !
    ; Answer == no ->
        !
    ;
        write('Please enter yes. or no.'), nl,
        fail
    ),
    ( Answer == yes ->
        PatientSymptoms = [Symptom|More]
    ;
        PatientSymptoms = More
    ),
    ask_symptoms(Rest, More).


% 6. CERTAINTY FACTOR CALCULATION

% Get certainty factors for matching symptoms
get_matching_factors([], _, []).

get_matching_factors([Symptom|Rest], Disease, [CF|Remaining]) :-
    disease_symptom(Disease, Symptom, CF),
    get_matching_factors(Rest, Disease, Remaining).

get_matching_factors([Symptom|Rest], Disease, Factors) :-
    \+ disease_symptom(Disease, Symptom, _),
    get_matching_factors(Rest, Disease, Factors).

% Calculate the sum of certainty factors
sum_factors([], 0).

sum_factors([CF|Rest], Total) :-
    sum_factors(Rest, Remaining),
    Total is CF + Remaining.

% Calculate average certainty as a percentage
calculate_confidence(Disease, PatientSymptoms, Confidence) :-
    get_matching_factors(PatientSymptoms, Disease, Factors),
    Factors \= [],
    length(Factors, Number),
    sum_factors(Factors, Total),
    Confidence is (Total / Number) * 100.

% Display confidence
show_confidence(Disease, PatientSymptoms) :-
    calculate_confidence(Disease, PatientSymptoms, Confidence),
    format('Disease: ~w~n', [Disease]),
    format('Confidence: ~2f percent~n', [Confidence]).


% 7. EXPLANATION FACILITY

% Find symptoms supporting a diagnosis
supporting_symptoms(Disease, PatientSymptoms, Matches) :-
    findall(Symptom,
            (member(Symptom, PatientSymptoms),
             disease_symptom(Disease, Symptom, _)),
            Matches).

% Print supporting symptoms
print_symptoms([]) :-
    write('No matching symptoms found.'), nl.

print_symptoms([Symptom|Rest]) :-
    format('- ~w~n', [Symptom]),
    print_symptoms(Rest).

% Explain a diagnosis
explain_diagnosis(Disease, PatientSymptoms) :-
    supporting_symptoms(Disease, PatientSymptoms, Matches),
    format('~nExplanation for possible ~w:~n', [Disease]),
    write('The following symptoms support this diagnosis:'), nl,
    ( Matches == [] ->
        write('No matching symptoms found.'), nl
    ;
        print_symptoms(Matches)
    ).


% 8. DISPLAY DIAGNOSES

show_diagnoses([], _).

show_diagnoses([Disease|Rest], PatientSymptoms) :-
    explain_diagnosis(Disease, PatientSymptoms),
    show_confidence(Disease, PatientSymptoms),
    nl,
    show_diagnoses(Rest, PatientSymptoms).


% 9. MAIN INTERACTIVE DIAGNOSIS SYSTEM

interactive_diagnosis :-
    write('======================================'), nl,
    write('       PROLOG DISEASE DIAGNOSIS'), nl,
    write('======================================'), nl,

    symptom_list(Symptoms),

    write('Please answer the following questions.'), nl,
    write('Enter yes. or no. followed by a full stop.'), nl, nl,

    ask_symptoms(Symptoms, PatientSymptoms),

    nl,
    write('Your reported symptoms are: '),
    write(PatientSymptoms), nl, nl,

    write('Checking for possible diseases...'), nl,

    findall(Disease,
            (disease(Disease),
             diagnose_enough(Disease, PatientSymptoms)),
            Diagnoses),

    ( Diagnoses == [] ->
        write('No disease matched the required symptoms.'), nl
    ;
        write('Possible diseases: '),
        write(Diagnoses), nl,
        show_diagnoses(Diagnoses, PatientSymptoms)
    ).
