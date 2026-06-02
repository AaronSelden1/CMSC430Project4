// CMSC 430 Compiler Theory and Design
// Aaron Selden
// Project 4 Skeleton
// UMGC CITE
// Summer 2023

// This file contains type definitions and the function
// prototypes for the type checking functions
#include <string>
using namespace std;

typedef char* CharPtr;

enum Types {MISMATCH, INT_TYPE, REAL_TYPE, CHAR_TYPE, NONE};

void checkAssignment(Types lValue, Types rValue, string message);
Types checkWhen(Types true_, Types false_);
Types checkSwitch(Types case_, Types when, Types other);
Types checkCases(Types left, Types right);
Types checkArithmetic(Types left, Types right);
Types checkIf(Types condType, Types thenType, Types elsifType, Types elseType);
Types checkFold(Types directionType, Types operatorType, Types listType);
Types checkListElements(Types left, Types right);
Types checkSubscript(Types listType, Types indexType);
Types checkRelation(Types left, Types right);
Types checkRemainder(Types left, Types right);
