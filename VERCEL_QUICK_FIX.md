# Vercel Service Worker мәселесі - Жедел шешу

## ⚠️ Мәселе
Vercel-де service worker ескі версияны кэштейді, сондықтан `YOUR_WEB_API_KEY` пайдаланылады.

## ✅ Шешу (3 қадам)

### 1. Браузерде Service Worker-ді тазарту

**Ең оңай жол - Консольде:**
1. Сайтты ашыңыз: https://sapatour.vercel.app
2. F12 басыңыз
3. Console табына өтіңіз
4. Мына кодты енгізіп Enter басыңыз:

```javascript
navigator.serviceWorker.getRegistrations().then(function(registrations) {
  for(let registration of registrations) {
    registration.unregister();
  }
  console.log('Service Worker тазартылды! Бетті жаңартыңыз.');
});
```

5. Бетті жаңартыңыз (Ctrl+Shift+R)

### 2. Vercel-де қайта деплой

```bash
git add .
git commit -m "Fix Firebase web config and service worker"
git push
```

Vercel автоматты түрде қайта деплой жасайды.

### 3. Тестілеу

1. Service Worker-ді тазартыңыз (1-қадам)
2. Браузер кэшін тазартыңыз (Ctrl+Shift+Delete)
3. Инкогнито режимінде тестілеңіз (Ctrl+Shift+N)
4. Регистрацияны қайталаңыз
5. F12 → Network → signUp запросын тексеріңіз

## 🔍 API ключты тексеру

Network табында (F12) `signUp` запросын табыңыз:
- ✅ Дұрыс: `key=AIzaSyCTI7ZcezOcjQy5N0ofqj5q_FeJoSMxabo`
- ❌ Қате: `key=YOUR_WEB_API_KEY`

## 📝 Не істелді?

1. ✅ `vercel.json` жаңартылды - кэш баптаулары
2. ✅ `web/index.html` жаңартылды - service worker авто-тазарту
3. ✅ `firebase_options.dart` дұрыс конфигурациямен

## ⚡ Жедел тестілеу

Егер уақыт жоқ болса:
1. Инкогнито режимінде ашыңыз (Ctrl+Shift+N)
2. Сайтты ашыңыз
3. Регистрацияны тестілеңіз

Инкогнито режимінде кэш жоқ, сондықтан жаңа версия жүктеледі.

---

**Ескерту**: Бірінші рет service worker-ді тазарту қажет. Кейіннен бәрі автоматты түрде жұмыс істейді.



