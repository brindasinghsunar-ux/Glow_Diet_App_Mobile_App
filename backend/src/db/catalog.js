const allergies = [
  ['dairy', 'Dairy'],
  ['nuts', 'Nuts'],
  ['peanuts', 'Peanuts'],
  ['eggs', 'Eggs'],
  ['gluten', 'Gluten'],
  ['soy', 'Soy'],
  ['other', 'Other'],
];

const injuries = [
  ['wrist', 'Wrist'],
  ['knee', 'Knee'],
  ['back', 'Back'],
  ['shoulder', 'Shoulder'],
  ['ankle', 'Ankle'],
  ['other', 'Other'],
];

const foods = [
  food('Vegetable poha', 'Flattened rice with mustard seed, onion, peas, and lemon. A low-cost hostel breakfast.', 'breakfast', 290, 7, 48, 5, '', 'vegan', 'weight_loss,wellness,maintenance', 'low', 1, '1 plate', 'bowl'),
  food('Coconut rice porridge', 'Soft rice porridge simmered with coconut milk and cinnamon. Gluten-free.', 'breakfast', 310, 5, 46, 2, '', 'vegan', 'wellness,maintenance', 'low', 1, '1 bowl', 'bowl'),
  food('Moong chilla', 'Savory lentil pancake with tomato and onion. High in protein for a plant breakfast.', 'breakfast', 280, 16, 32, 8, '', 'vegan', 'muscle_gain,weight_loss,wellness', 'low', 1, '2 chillas', 'pan'),
  food('Curd fruit bowl', 'Plain curd with banana and a few seeds. Cooling and simple.', 'breakfast', 260, 12, 34, 3, 'dairy', 'vegetarian', 'wellness,maintenance', 'low', 1, '1 bowl', 'fruit'),
  food('Egg bhurji and roti', 'Spiced scrambled eggs with one whole-wheat roti.', 'breakfast', 360, 22, 28, 4, 'eggs,gluten', 'eggetarian', 'muscle_gain,maintenance', 'low', 1, '2 eggs + 1 roti', 'egg'),
  food('Tofu scramble', 'Crumbed tofu with pepper, onion, and spinach.', 'breakfast', 270, 20, 12, 4, 'soy', 'vegan', 'muscle_gain,weight_loss', 'medium', 1, '1 plate', 'pan'),
  food('Peanut toast', 'Whole-grain toast with peanut butter and banana slices.', 'breakfast', 380, 13, 42, 6, 'peanuts,gluten', 'vegan', 'muscle_gain,maintenance', 'low', 1, '2 slices', 'toast'),
  food('Dal rice', 'Home-style lentil dal with rice, cucumber, and lemon. Budget hostel lunch.', 'lunch', 480, 18, 78, 11, '', 'vegan', 'wellness,maintenance,weight_loss', 'low', 1, '1 plate', 'bowl'),
  food('Rajma chawal', 'Kidney bean curry with rice. Filling and inexpensive.', 'lunch', 520, 20, 82, 16, '', 'vegan', 'muscle_gain,maintenance,wellness', 'low', 1, '1 plate', 'bowl'),
  food('Chickpea salad plate', 'Chana, tomato, cucumber, onion, and lemon. No cooking required.', 'lunch', 340, 15, 42, 12, '', 'vegan', 'weight_loss,wellness', 'low', 1, '1 bowl', 'salad'),
  food('Paneer rice bowl', 'Paneer, rice, and sautéed vegetables.', 'lunch', 560, 28, 58, 6, 'dairy', 'vegetarian', 'muscle_gain,maintenance', 'medium', 0, '1 bowl', 'bowl'),
  food('Chicken rice bowl', 'Home-cooked chicken, rice, and a vegetable side.', 'lunch', 540, 38, 52, 5, '', 'meat', 'muscle_gain,maintenance', 'medium', 0, '1 bowl', 'bowl'),
  food('Egg fried rice', 'Rice tossed with eggs and mixed vegetables.', 'lunch', 490, 20, 64, 4, 'eggs', 'eggetarian', 'maintenance,muscle_gain', 'low', 1, '1 plate', 'pan'),
  food('Vegetable khichdi', 'Soft rice and moong khichdi with ghee omitted. Gentle and cheap.', 'lunch', 400, 14, 68, 7, '', 'vegan', 'wellness,weight_loss,maintenance', 'low', 1, '1 bowl', 'bowl'),
  food('Fish and vegetables', 'Baked or pan-cooked fish with a large vegetable side.', 'lunch', 420, 36, 12, 5, '', 'pescatarian', 'muscle_gain,weight_loss', 'medium', 0, '1 plate', 'plate'),
  food('Lentil soup and rice', 'Thick lentil soup with a small serving of rice.', 'dinner', 410, 19, 62, 12, '', 'vegan', 'weight_loss,wellness,maintenance', 'low', 1, '1 bowl', 'soup'),
  food('Palak tofu', 'Spinach and tofu with spices, served with a small portion of rice.', 'dinner', 390, 22, 36, 7, 'soy', 'vegan', 'muscle_gain,weight_loss', 'medium', 1, '1 plate', 'pan'),
  food('Millet vegetable bowl', 'Foxtail millet with mixed vegetables and lemon.', 'dinner', 360, 10, 58, 9, '', 'vegan', 'weight_loss,wellness', 'low', 1, '1 bowl', 'bowl'),
  food('Chicken stew and rice', 'Light chicken stew with rice. Salt kept moderate.', 'dinner', 510, 36, 54, 4, '', 'meat', 'muscle_gain,maintenance', 'medium', 0, '1 plate', 'soup'),
  food('Beans and chapati', 'Spiced white beans with one chapati and salad.', 'dinner', 450, 18, 66, 13, 'gluten', 'vegan', 'wellness,maintenance,muscle_gain', 'low', 1, '1 plate', 'plate'),
  food('Eggplant stir-fry rice', 'Roasted eggplant, peppers, and rice.', 'dinner', 380, 8, 64, 8, '', 'vegan', 'weight_loss,wellness', 'low', 1, '1 plate', 'pan'),
  food('Roasted chana', 'Dry roasted chickpeas with chili and lime.', 'snack', 180, 10, 24, 7, '', 'vegan', 'weight_loss,wellness,muscle_gain', 'low', 1, '1 handful', 'snack'),
  food('Apple and almonds', 'One apple with a small handful of almonds.', 'snack', 220, 6, 24, 5, 'nuts', 'vegan', 'wellness,weight_loss', 'medium', 1, '1 apple + 10 almonds', 'fruit'),
  food('Banana', 'A ripe banana. Easy hostel snack.', 'snack', 105, 1, 27, 3, '', 'vegan', 'wellness,maintenance', 'low', 1, '1 medium', 'fruit'),
  food('Yogurt cup', 'Plain yogurt. No added sugar.', 'snack', 140, 10, 8, 0, 'dairy', 'vegetarian', 'muscle_gain,wellness', 'low', 1, '1 cup', 'bowl'),
  food('Boiled eggs', 'Two boiled eggs with pepper.', 'snack', 156, 13, 1, 0, 'eggs', 'eggetarian', 'muscle_gain,weight_loss', 'low', 1, '2 eggs', 'egg'),
  food('Peanut banana snack', 'Banana with a spoon of peanut butter.', 'snack', 250, 7, 30, 4, 'peanuts', 'vegan', 'muscle_gain,maintenance', 'low', 1, '1 banana', 'snack'),
  food('Hummus and cucumber', 'Hummus with cucumber sticks.', 'snack', 190, 7, 16, 5, '', 'vegan', 'weight_loss,wellness', 'medium', 1, '1 small bowl', 'salad'),
  food('Coconut rice cake', 'Steamed rice cake. Light evening snack.', 'snack', 160, 3, 34, 1, '', 'vegan', 'wellness,maintenance', 'low', 1, '2 pieces', 'snack'),
  food('Soy yogurt and berries', 'Fortified soy yogurt with mixed berries.', 'snack', 170, 8, 22, 3, 'soy', 'vegan', 'wellness,muscle_gain', 'medium', 0, '1 cup', 'fruit'),
];

function food(name, description, mealType, calories, protein, carbs, fiber, allergens, diet, goals, budget, hostel, serving, imageKey) {
  return {
    name,
    description,
    mealType,
    calories,
    protein,
    carbs,
    fiber,
    allergens,
    diet,
    goals,
    budget,
    hostel,
    serving,
    imageKey,
  };
}

const workouts = [
  workout('Low-impact cardio', 'fat_loss', 15, 'Beginner', 'A short cardio circuit that prefers marching and standing work over jumping.', 'cardio', [
    ex('March in place', 'Stand tall and march with a soft knee lift. Keep the movement quiet.', 40, 15, 'knee,ankle', 'Seated march', 'Sit tall and march your feet under the chair without lifting the knees high.', ''),
    ex('Step touch', 'Step side to side at a comfortable pace. Arms swing naturally.', 40, 15, 'ankle,knee', 'Seated heel tap', 'Sit and tap one heel forward at a time.', ''),
    ex('Standing knee drive', 'Lift one knee toward hip height while holding a wall if you need balance.', 40, 20, 'knee,ankle', 'Standing arm swing', 'March the arms only while keeping both feet planted.', 'shoulder'),
    ex('Easy cooldown walk', 'Walk slowly in place or around the room and lengthen your breath.', 60, 0, 'ankle', 'Seated breathing', 'Sit with both feet flat and take slow breaths for one minute.', ''),
  ]),
  workout('Full-body foundations', 'full_body', 20, 'Beginner', 'A balanced home session. Wrist-heavy and jump-based moves have standing alternatives.', 'full', [
    ex('Bodyweight squat to a chair', 'Sit back to a chair, then stand. Keep the whole foot down.', 40, 20, 'knee', 'Glute bridge', 'Lie on your back, feet flat, and lift the hips a comfortable height.', 'back'),
    ex('Push-up', 'Hands under shoulders, body in a line. Lower with control.', 30, 20, 'wrist,shoulder', 'Wall chest press', 'Press your palms together at chest height and hold, then release.', ''),
    ex('High plank', 'Hold a straight line from head to heels on your hands.', 25, 20, 'wrist,shoulder', 'Standing core brace', 'Stand, exhale, and gently draw the ribs toward the hips without holding your breath.', ''),
    ex('Reverse lunge', 'Step one foot back and lower until the back knee is comfortable.', 40, 20, 'knee,ankle', 'Standing hip hinge', 'Soft knees, push hips back slightly, then stand. No deep squat.', 'back'),
    ex('Bird dog', 'On hands and knees, reach the opposite arm and leg. Move slowly.', 40, 15, 'wrist,back,knee', 'Seated arm reach', 'Sit tall and reach one arm overhead only as far as the shoulder allows.', 'shoulder'),
  ]),
  workout('Core control', 'core', 12, 'Beginner', 'Core work that can be swapped for standing braces when the floor is not a good idea.', 'core', [
    ex('Dead bug', 'On your back, lower the opposite arm and leg while the lower back stays comfortable.', 40, 20, 'back', 'Standing core brace', 'Stand and gently brace the abdomen as you exhale.', ''),
    ex('High plank', 'Hold a high plank. Drop the knees if you need a shorter lever.', 25, 20, 'wrist,shoulder', 'Standing core brace', 'Stand, exhale, and gently draw the ribs toward the hips without holding your breath.', ''),
    ex('Side-lying leg lift', 'Lie on one side and lift the top leg a small distance.', 30, 15, '', null, null, ''),
    ex('Sit-up', 'Curl the trunk up from the floor.', 30, 20, 'back', 'Seated tall breath', 'Sit on a chair, feet flat, and breathe slowly. Do not force the spine to round.', ''),
  ]),
  workout('Lower-body strength', 'lower_body', 18, 'Intermediate', 'Legs and hips. Jumping, deep squats, and lunges are removed when the knee or ankle is flagged.', 'lower', [
    ex('Jump squat', 'Squat, then jump, and land softly.', 30, 25, 'knee,ankle,back', 'Sit-to-stand', 'Stand up from a chair without using momentum. No jump.', 'knee'),
    ex('Reverse lunge', 'Step back into a lunge and push through the front foot to stand.', 40, 20, 'knee,ankle', 'Glute bridge', 'Lift the hips from the floor only as high as the back stays comfortable.', 'back'),
    ex('Chair squat', 'Lower until you touch the chair, then stand.', 40, 20, 'knee', 'Standing calf raise hold', 'If knees are sore, skip loaded knee bends. Hold a wall and rise onto the toes only if the ankles allow.', 'ankle'),
    ex('Glute bridge', 'Drive through the heels and pause at the top.', 40, 15, 'back', 'Seated knee extension', 'Sit and straighten one knee, then lower. Skip if the knee is injured.', 'knee'),
  ]),
  workout('Upper-body strength', 'upper_body', 18, 'Intermediate', 'Pushing and pulling patterns with shoulder- and wrist-friendly swaps.', 'upper', [
    ex('Push-up', 'Full or knee push-up with a rigid torso.', 30, 25, 'wrist,shoulder', 'Towel squeeze', 'Hold a rolled towel at the chest and squeeze the palms together.', ''),
    ex('Pike push-up', 'Hips high, bend the elbows to move the head toward the floor.', 30, 25, 'shoulder,wrist', 'Scapular squeeze', 'Stand and gently draw the shoulder blades together, then release.', ''),
    ex('Overhead press', 'Press the arms overhead. Use water bottles only if the shoulders feel well.', 40, 20, 'shoulder', 'Side-lying leg lift', 'Skip overhead work. Do a comfortable side-lying leg lift instead.', ''),
    ex('Bent-over row', 'Hinge and pull the elbows back. This loads the back.', 40, 20, 'back', 'Seated row squeeze', 'Sit tall and imagine pulling elbows toward the ribs without a hinge.', 'shoulder'),
  ]),
  workout('Morning mobility', 'mobility', 12, 'Beginner', 'Slow range-of-motion. Nothing should pinch or force a joint.', 'mobility', [
    ex('Neck turns', 'Look left and right only through a comfortable range.', 30, 10, '', null, null, ''),
    ex('Shoulder rolls', 'Roll the shoulders slowly backward.', 30, 10, 'shoulder', 'Ankle alphabet seated', 'If shoulders are sore, sit and draw the alphabet with one foot, only if the ankle allows.', 'ankle'),
    ex('Cat-cow', 'On hands and knees, slowly round and gently extend the spine.', 40, 10, 'wrist,knee,back', 'Seated spinal sit-tall', 'Sit and alternate a small slump with sitting tall. Do not force the back.', ''),
    ex('Ankle circles', 'Circle one ankle slowly while holding a wall.', 30, 10, 'ankle', 'Wrist-free breathing', 'Stand and breathe. Skip ankle circles.', ''),
  ]),
  workout('Quick 10', 'quick', 10, 'Beginner', 'Ten minutes when the day is crowded. Impact and wrist loading can be removed.', 'quick', [
    ex('Jumping jacks', 'A light jumping jack at your own pace.', 30, 15, 'knee,ankle,back', 'Step touch', 'Step side to side. No jumping.', 'knee,ankle'),
    ex('Push-up', 'A short set of push-ups.', 25, 15, 'wrist,shoulder', 'Wall chest press', 'Press the palms together in front of the chest.', ''),
    ex('High knees', 'Drive the knees up quickly.', 30, 15, 'knee,ankle', 'March in place', 'March slowly. Skip if the knee or ankle is injured.', 'knee,ankle'),
    ex('High plank', 'Hold a short plank.', 20, 15, 'wrist,shoulder', 'Standing core brace', 'Brace gently while standing and breathing.', ''),
  ]),
  workout('Stretch and unwind', 'mobility', 14, 'Beginner', 'A quiet finish to the day. Skip any stretch that creates pain.', 'stretch', [
    ex('Chest opener', 'Clasp hands behind the back only if the shoulders allow. Otherwise open the arms wide in front of a wall.', 30, 10, 'shoulder', 'Seated breath', 'Rest the hands on the thighs and breathe.', ''),
    ex('Hamstring reach', 'Hinge slightly and reach toward one shin. Keep the back long.', 30, 10, 'back', 'Seated ankle pump', 'Point and flex the foot while seated, if the ankle allows.', 'ankle'),
    ex('Figure-four stretch', 'Ankle over the opposite knee. Skip if the knee feels pinched.', 30, 10, 'knee', 'Standing hip shift', 'Shift weight gently from one foot to the other.', 'ankle'),
    ex('Child pose', 'Sit the hips toward the heels and reach the arms forward.', 40, 0, 'knee,ankle,shoulder', 'Seated forward rest', 'Sit in a chair and rest the forearms on the thighs.', ''),
  ]),
];

function workout(name, category, duration, difficulty, description, imageKey, exercises) {
  return { name, category, duration, difficulty, description, imageKey, exercises };
}

function ex(name, instructions, duration, rest, contraindications, alternativeName, alternativeInstructions, alternativeContraindications) {
  return {
    name,
    instructions,
    duration,
    rest,
    contraindications,
    alternativeName,
    alternativeInstructions,
    alternativeContraindications: alternativeContraindications || '',
  };
}

module.exports = { allergies, injuries, foods, workouts };
