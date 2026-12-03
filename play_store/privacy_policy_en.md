# Privacy Policy — Azimiam

Last updated: December 2025

Publisher: WildZimut (Azimiam project, public repository: https://github.com/CharlieG42/Azimiam)

## General principle

Azimiam is designed to run **entirely on your device**. The publisher does not collect, receive, or store **any** of your personal data. There is no user account, no advertising, no analytics, and no data resale.

## Data stored locally on your device

All of the following data stays on your phone, in the app's private storage:

- your **profile** (height, age, sex, activity level, weight goal) and your **nutrition goals**;
- your **food diary** (meals, foods, quantities, nutritional values), your **favorites**, your **custom foods**;
- your **weight entries** and progress history;
- your declared **workouts**;
- the **meal photo** you take for analysis (archived in the app and shown in the diary);
- your **API key** for the vision AI service and the selected model name.

You can export part of this data as CSV (diary, weight entries, activities) from the app at any time. Data is deleted by clearing the app's data in Android settings or by uninstalling the app.

## Meal photo and third-party AI call

When you use photo analysis, the meal photo is sent, **encrypted (HTTPS)**, to the vision AI API **you configured yourself** (by default Mistral's API, `api.mistral.ai`), along with your own API key. This transmission only happens on your explicit action (the analyze button) and is used solely to identify the foods in the photo.

- The Azimiam publisher never receives, sees, or stores **any photo**.
- Processing is performed by the AI provider you chose, under its own privacy policy (Mistral AI: https://mistral.ai/legal/privacy-policy).
- Without an API key configured, the app works entirely with manual entry and **no data ever leaves your device**.

## Health Connect data (Android 14+)

With your explicit consent (Android's Health Connect permission screen), Azimiam **reads only**, on your device: workouts, steps, floors climbed, weight, distance, total and active calories, sleep, and heart rate. This data is used to automatically fill your activity diary and tracking. It is **never transmitted** to the publisher or any third party.

## Health data and the Play Store

Azimiam declares to Google Play that it reads health data via Health Connect. This data is processed **locally only** and is neither shared nor sold.

## Your rights (GDPR)

Under the GDPR you have rights of access, rectification, erasure, objection, and portability over the data stored in the app. Since everything is stored locally, you exercise these rights directly in the app (edit/delete meals, weight entries, activities, custom foods) or by clearing the app's data. For any question, open an issue at https://github.com/CharlieG42/Azimiam.

## Changes

This policy may be updated; the current version is the one published with the app and on the project repository.
