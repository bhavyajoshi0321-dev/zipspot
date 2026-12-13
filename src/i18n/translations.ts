export type AppLanguage = 'en' | 'gu' | 'hi';

export interface TranslationBundle {
  tagline: string;
  roleDriver: string;
  roleAttendant: string;
  roleAdmin: string;
  navFindParking: string;
  navMyVehicles: string;
  navGatePasses: string;
  navSignIn: string;
  heroTitleStart: string;
  heroTitleAccent: string;
  heroSubtitle: string;
  heroDestinationLabel: string;
  heroCta: string;
  discoveryHeading: string;
  howItWorksHeading: string;
  howItWorksSub: string;
  myReservations: string;
  digitalParkingPass: string;
  savePassPng: string;
  printPass: string;
  navigate: string;
  extendOneHour: string;
  expiringSoon: string;
}

export const TRANSLATIONS: Record<AppLanguage, TranslationBundle> = {
  en: {
    tagline: 'Find your spot. Get moving.',
    roleDriver: 'Driver',
    roleAttendant: 'Attendant',
    roleAdmin: 'Admin',
    navFindParking: 'Find Parking',
    navMyVehicles: 'My Vehicles',
    navGatePasses: 'Gate Passes',
    navSignIn: 'Sign In',
    heroTitleStart: 'Find your spot.',
    heroTitleAccent: 'Get moving.',
    heroSubtitle:
      'ZipSpot delivers instant smart parking reservations across Gujarat. Powered by Supabase atomic locking, seamless FamPay UPI checkout, and automated gate passes.',
    heroDestinationLabel: 'Destination / Landmark',
    heroCta: 'Find Guaranteed Spots',
    discoveryHeading: 'Explore Gujarat Smart Parking Hubs',
    howItWorksHeading: 'How ZipSpot Works',
    howItWorksSub:
      'Four effortless steps from finding your destination to pulling into your guaranteed parking bay.',
    myReservations: 'My Reservations',
    digitalParkingPass: 'Digital Parking Pass',
    savePassPng: 'Save Pass PNG',
    printPass: 'Print Pass',
    navigate: 'Navigate',
    extendOneHour: 'Extend +1 hr',
    expiringSoon: 'Expiring Soon',
  },
  gu: {
    tagline: 'તમારી જગ્યા શોધો. આગળ વધો.',
    roleDriver: 'ડ્રાઇવર',
    roleAttendant: 'એટેન્ડન્ટ',
    roleAdmin: 'એડમિન',
    navFindParking: 'પાર્કિંગ શોધો',
    navMyVehicles: 'મારા વાહનો',
    navGatePasses: 'ગેટ પાસ',
    navSignIn: 'સાઇન ઇન',
    heroTitleStart: 'તમારી જગ્યા શોધો.',
    heroTitleAccent: 'આગળ વધો.',
    heroSubtitle:
      'ZipSpot ગુજરાતના શહેરોમાં તાત્કાલિક સ્માર્ટ પાર્કિંગ બુકિંગ, સુરક્ષિત UPI/Razorpay ચુકવણી અને ઓટોમેટેડ QR ગેટ પાસ આપે છે.',
    heroDestinationLabel: 'સ્થળ / વિસ્તાર',
    heroCta: 'ખાતરીપૂર્વક સ્પોટ શોધો',
    discoveryHeading: 'ગુજરાત સ્માર્ટ પાર્કિંગ હબ્સ જુઓ',
    howItWorksHeading: 'ZipSpot કેવી રીતે કામ કરે છે',
    howItWorksSub:
      'સ્થળ શોધવાથી લઈને તમારા આરક્ષિત બે સુધી પહોંચવાના ચાર સરળ પગલાં.',
    myReservations: 'મારા બુકિંગ',
    digitalParkingPass: 'ડિજિટલ પાર્કિંગ પાસ',
    savePassPng: 'પાસ PNG સેવ કરો',
    printPass: 'પાસ પ્રિન્ટ કરો',
    navigate: 'દિશાઓ',
    extendOneHour: '+1 કલાક વધારો',
    expiringSoon: 'સમય પૂરો થવાની તૈયારીમાં',
  },
  hi: {
    tagline: 'अपनी जगह खोजें। आगे बढ़ें।',
    roleDriver: 'ड्राइवर',
    roleAttendant: 'अटेंडेंट',
    roleAdmin: 'एडमिन',
    navFindParking: 'पार्किंग खोजें',
    navMyVehicles: 'मेरे वाहन',
    navGatePasses: 'गेट पास',
    navSignIn: 'साइन इन',
    heroTitleStart: 'अपनी जगह खोजें।',
    heroTitleAccent: 'आगे बढ़ें।',
    heroSubtitle:
      'ZipSpot गुजरात के प्रमुख शहरों में तुरंत स्मार्ट पार्किंग बुकिंग, सुरक्षित UPI/Razorpay भुगतान और ऑटोमेटेड QR गेट पास प्रदान करता है।',
    heroDestinationLabel: 'गंतव्य / लैंडमार्क',
    heroCta: 'गारंटीड स्पॉट खोजें',
    discoveryHeading: 'गुजरात स्मार्ट पार्किंग हब देखें',
    howItWorksHeading: 'ZipSpot कैसे काम करता है',
    howItWorksSub:
      'अपनी मंज़िल खोजने से लेकर आरक्षित पार्किंग बे में प्रवेश करने के चार आसान चरण।',
    myReservations: 'मेरी बुकिंग',
    digitalParkingPass: 'डिजिटल पार्किंग पास',
    savePassPng: 'पास PNG सेव करें',
    printPass: 'पास प्रिंट करें',
    navigate: 'नेविगेट करें',
    extendOneHour: '+1 घंटा बढ़ाएं',
    expiringSoon: 'जल्द समाप्त हो रहा है',
  },
};

export function getTranslations(lang: AppLanguage): TranslationBundle {
  return TRANSLATIONS[lang] || TRANSLATIONS.en;
}
