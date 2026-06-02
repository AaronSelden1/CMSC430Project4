// CMSC 430 Compiler Theory and Design
// Aaron Selden
// Project 4 Skeleton
// UMGC CITE
// Summer 2023

// This file contains the bodies of the type checking functions

#include <string>
#include <vector>

using namespace std;

#include "listing.h"
#include "types.h"


void checkAssignment(Types lValue, Types rValue, string message) {
	if (lValue == MISMATCH || rValue == MISMATCH)
        return;
    if (lValue == rValue)
        return;
    if (lValue == INT_TYPE && rValue == REAL_TYPE){
        appendError (GENERAL_SEMANTIC, "Illegal narrowing " + message);
        return;
    }
    appendError(GENERAL_SEMANTIC, "Type mismatch on " + message);
}
Types checkFold(Types directionType, Types operatorType, Types listType){
if (listType == MISMATCH)
        return MISMATCH;
    if (listType != INT_TYPE && listType != REAL_TYPE) {
        appendError(GENERAL_SEMANTIC, "Fold Requires A Numeric List");
        return MISMATCH;
    }
    return listType;
}
Types checkWhen(Types true_, Types false_) {
	if (true_ == MISMATCH || false_ == MISMATCH)
		return MISMATCH;
	if (true_ != false_)
		appendError(GENERAL_SEMANTIC, "When Types Mismatch ");
	return true_;
}

Types checkSubscript(Types listType, Types indexType){
if (listType == MISMATCH || indexType == MISMATCH)
    return MISMATCH;
if (indexType != INT_TYPE){
    appendError(GENERAL_SEMANTIC, "List subscript must be integer");
    return MISMATCH;
    }
return listType;
}

Types checkRelation(Types left, Types right){
if (left == MISMATCH || right == MISMATCH)
    return MISMATCH;
if ((left == CHAR_TYPE && (right == INT_TYPE || right == REAL_TYPE))||(right == CHAR_TYPE && (left == INT_TYPE || left == REAL_TYPE))){
    appendError(GENERAL_SEMANTIC, "Character literals cannot be compared to numeric expressions");
    return MISMATCH;
    }
return INT_TYPE;
}

Types checkSwitch(Types case_, Types when, Types other) {
	if (case_ != INT_TYPE)
		appendError(GENERAL_SEMANTIC, "Switch Expression Not Integer");
	return checkCases(when, other);
}

Types checkCases(Types left, Types right) {
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == NONE || left == right)
		return right;
	appendError(GENERAL_SEMANTIC, "Case Types Mismatch");
	return MISMATCH;
}

Types checkListElements(Types left, Types right){
if (left == MISMATCH || right == MISMATCH)
    return MISMATCH;

if (left != right){
    appendError(GENERAL_SEMANTIC, "List element types do not match");
    return MISMATCH;
    }
return left;
}

Types checkArithmetic(Types left, Types right) {
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == INT_TYPE && right == INT_TYPE)
		return INT_TYPE;
    if (left == REAL_TYPE || right == REAL_TYPE)
        return REAL_TYPE;
	appendError(GENERAL_SEMANTIC, "Integer Type Required");
	return MISMATCH;
}

Types checkIf(Types condType, Types thenType, Types elsifType, Types elseType) {
    if (condType != INT_TYPE && condType != MISMATCH)
        appendError(GENERAL_SEMANTIC, "If Condition Not Integer");
    if (thenType == MISMATCH || elsifType == MISMATCH || elseType == MISMATCH)
        return MISMATCH;
    // collapse NONE (absent branches) before comparing
    Types result = thenType;
    if (elsifType != NONE && elsifType != result) {
        appendError(GENERAL_SEMANTIC, "If-Elsif-Else Type Mismatch");
        return MISMATCH;
    }
    if (elseType != NONE && elseType != result) {
        appendError(GENERAL_SEMANTIC, "If-Elsif-Else Type Mismatch");
        return MISMATCH;
    }
    return result;
}

Types checkRemainder(Types left, Types right){
if (left == MISMATCH || right == MISMATCH)
    return MISMATCH;
if (left == INT_TYPE && right == INT_TYPE)
    return INT_TYPE;
appendError (GENERAL_SEMANTIC, "Remainder operator requires integer operands");
return MISMATCH;
}
