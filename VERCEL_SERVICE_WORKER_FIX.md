# Vercel-де Service Worker мәселесін шешу

## Мәселе
Vercel-де публикацияланған веб-версияда service worker ескі версияны кэштейді және `YOUR_WEB_API_KEY` пайдаланады.

## Шешу жолдары

### 1. Service Worker-ді тазарту (Браузерде)

**Chrome/Edge:**
1. F12 басыңыз (Developer Tools)
2. Application табына өтіңіз
3. Sol жақта "Service Workers" табын табыңыз
4. Сіздің доменіңізді табыңыз
5. "Unregister" батырмасын басыңыз
6. "Clear storage" табына өтіңіз
7. "Clear site data" батырмасын басыңыз
8. Бетті жаңартыңыз (Ctrl+Shift+R)

**Немесе консольде:**
```javascript
// Браузер консольінде (F12 → Console) орындаңыз:
navigator.serviceWorker.getRegistrations().then(function(registrations) {
  for(let registration of registrations) {
    registration.unregister();
  }
});
```

### 2. Vercel-де қайта деплой жасау

1. Git-те өзгерістерді commit жасаңыз:
```bash
git add .
git commit -m "Fix Firebase web config"
git push
```

2. Vercel автоматты түрде қайта деплой жасайды

3. Деплой аяқталғаннан кейін:
   - Service Worker-ді тазартыңыз (1-қадам)
   - Браузер кэшін тазартыңыз
   - Бетті жаңартыңыз

### 3. Vercel конфигурациясын тексеру

`vercel.json` файлы жаңартылды:
- `main.dart.js` - кэш жоқ
- `flutter_service_worker.js` - кэш жоқ  
- `flutter_bootstrap.js` - кэш жоқ
- `index.html` - кэш жоқ

Бұл файлдар әр деплойда жаңа версияны жүктейді.

### 4. Тестілеу

1. Service Worker-ді тазартыңыз
2. Браузер кэшін тазартыңыз
3. Инкогнито режимінде тестілеңіз (Ctrl+Shift+N)
4. Регистрацияны қайталаңыз
5. Network табында (F12) API ключты тексеріңіз

### 5. Егер мәселе шешілмесе

**Vercel-де қолмен деплой:**
1. Vercel Dashboard → Ваш проект
2. "Redeploy" батырмасын басыңыз
3. "Use existing Build Cache" сөндіріңіз
4. "Redeploy" батырмасын басыңыз

**Немесе:**
```bash
# Локальда қайта құру
flutter clean
flutter pub get
flutter build web --release

# Vercel CLI арқылы деплой
vercel --prod
```

## Ескертулер

- Service Worker кэштейді - сондықтан ескі версия пайдаланылуы мүмкін
- Vercel кэштейді - сондықтан қайта деплой қажет
- Браузер кэштейді - сондықтан кэшті тазарту қажет

## Тестілеу алгоритмі

1. ✅ Service Worker-ді тазарту
2. ✅ Браузер кэшін тазарту  
3. ✅ Vercel-де қайта деплой
4. ✅ Инкогнито режимінде тестілеу
5. ✅ Network табында API ключты тексеру

Егер барлығы дұрыс болса, API ключ `AIzaSyCTI7ZcezOcjQy5N0ofqj5q_FeJoSMxabo` болуы керек.



