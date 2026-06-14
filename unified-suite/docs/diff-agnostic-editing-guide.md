# Diff-Agnostic Editing Guide

Describe edits as Atomic Logical Deltas rather than assuming a patch engine.

Each delta names target file, target structure, operation, intent, validation hook, and risk. The host editor or agent tool chooses the mechanical edit method.

## Host Responsibilities

A host may use patches, direct file APIs, editor transactions, or human edits. The suite only requires that the intended delta is explicit before modification and that validation follows afterward.

## Failure Handling

If the host edit primitive fails, report the target structure and choose a smaller delta. Do not broaden the edit or overwrite a file blindly.

