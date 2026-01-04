#!/usr/bin/env bash
set -e

echo "Этот скрипт создаст структуру проекта UstaGo и запушит её в указанный репозиторий."
read -p "Введите URL пустого GitHub репозитория (например https://github.com/USERNAME/UstaGo-mvp.git): " REPO_URL
if [ -z "$REPO_URL" ]; then
  echo "Ошибка: репозиторий не указан."
  exit 1
fi

ROOT_DIR="UstaGo-mvp"
if [ -d "$ROOT_DIR" ]; then
  echo "Каталог $ROOT_DIR уже существует. Удалить его и создать заново? (y/N)"
  read ans
  if [ "$ans" != "y" ] && [ "$ans" != "Y" ]; then
    echo "Отмена."
    exit 1
  else
    rm -rf "$ROOT_DIR"
  fi
fi

mkdir -p "$ROOT_DIR"
cd "$ROOT_DIR"

echo "Создаём файлы..."

# Top-level files
cat > README.md <<'EOF'
# UstaGo — mobile prototype + backend scaffold

This repository contains a minimal Expo mobile prototype (React Native) and a backend scaffold (Node.js + Express + Prisma + PostgreSQL via Docker) for the UstaGo project.

- mobile/: Expo app (prototype, local AsyncStorage mock backend)
- backend/: Express + Prisma scaffold, Dockerized, ready for local development via docker-compose

See README files in /mobile and /backend for run instructions.
EOF

cat > .gitignore <<'EOF'
node_modules/
.env
backend/node_modules/
mobile/node_modules/
**/.DS_Store
EOF

cat > docker-compose.yml <<'EOF'
version: '3.8'
services:
  db:
    image: postgres:14
    restart: unless-stopped
    environment:
      POSTGRES_USER: ustago
      POSTGRES_PASSWORD: ustago
      POSTGRES_DB: ustago_dev
    volumes:
      - db_data:/var/lib/postgresql/data
    ports:
      - '5432:5432'

  backend:
    build: ./backend
    restart: unless-stopped
    depends_on:
      - db
    environment:
      DATABASE_URL: 'postgresql://ustago:ustago@db:5432/ustago_dev'
      JWT_SECRET: 'change-me'
    ports:
      - '4000:4000'

volumes:
  db_data:
EOF

# Mobile
mkdir -p mobile/src/screens mobile/src/api

cat > mobile/package.json <<'EOF'
{"name":"UstaGo-mobile","version":"0.1.0","private":true,"main":"node_modules/expo/AppEntry.js","scripts":{"start":"expo start","android":"expo start --android","ios":"expo start --ios","web":"expo start --web"},"dependencies":{"expo":"^48.0.0","expo-status-bar":"~1.4.0","react":"18.2.0","react-native":"0.71.8","@react-navigation/native":"^6.1.6","@react-navigation/native-stack":"^6.9.12","@react-navigation/bottom-tabs":"^6.5.7","@react-native-async-storage/async-storage":"^1.19.0","uuid":"^9.0.0"},"devDependencies":{"@babel/core":"^7.20.0"}}
EOF

cat > mobile/app.json <<'EOF'
{"expo":{"name":"UstaGo","slug":"UstaGo-mobile","version":"0.1.0","sdkVersion":"48.0.0","platforms":["ios","android","web"]}}
EOF

cat > mobile/App.js <<'EOF'
import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { LocalizationProvider } from './src/i18n';
import HomeScreen from './src/screens/HomeScreen';
import CategoriesScreen from './src/screens/CategoriesScreen';
import CreateOrderScreen from './src/screens/CreateOrderScreen';
import MasterOrdersScreen from './src/screens/MasterOrdersScreen';
import OrderDetailScreen from './src/screens/OrderDetailScreen';
import { initializeMockData } from './src/api/mockApi';

initializeMockData(); // ensure seed categories

const Stack = createNativeStackNavigator();

export default function App() {
  return (
    <LocalizationProvider>
      <NavigationContainer>
        <Stack.Navigator initialRouteName="Home">
          <Stack.Screen name="Home" component={HomeScreen} options={{ title: 'UstaGo' }} />
          <Stack.Screen name="Categories" component={CategoriesScreen} options={{ title: 'Категории' }} />
          <Stack.Screen name="CreateOrder" component={CreateOrderScreen} options={{ title: 'Создать заявку' }} />
          <Stack.Screen name="MasterOrders" component={MasterOrdersScreen} options={{ title: 'Заявки (мастер)' }} />
          <Stack.Screen name="OrderDetail" component={OrderDetailScreen} options={{ title: 'Заявка' }} />
        </Stack.Navigator>
      </NavigationContainer>
    </LocalizationProvider>
  );
}
EOF

cat > mobile/src/i18n.js <<'EOF'
import React, { createContext, useContext, useState } from 'react';

const translations = {
  ru: {
    appName: 'UstaGo',
    home_title: 'Выберите роль',
    role_client: 'Клиент',
    role_master: 'Мастер',
    btn_categories: 'Категории услуг',
    btn_my_orders: 'Просмотреть заявки (мастер)',
    categories_title: 'Категории',
    create_order: 'Создать заявку',
    description: 'Описание проблемы',
    address: 'Адрес',
    send: 'Отправить',
    orders_title: 'Новые заявки',
    respond: 'Откликнуться',
    price: 'Цена',
    comment: 'Комментарий',
    accept: 'Принять',
    no_data: 'Данных нет',
    select_category: 'Выберите категорию'
  },
  en: {
    appName: 'UstaGo',
    home_title: 'Select role',
    role_client: 'Client',
    role_master: 'Master',
    btn_categories: 'Categories',
    btn_my_orders: 'View orders (master)',
    categories_title: 'Categories',
    create_order: 'Create order',
    description: 'Problem description',
    address: 'Address',
    send: 'Send',
    orders_title: 'New orders',
    respond: 'Respond',
    price: 'Price',
    comment: 'Comment',
    accept: 'Accept',
    no_data: 'No data',
    select_category: 'Select category'
  },
  uz_lat: {
    appName: "UstaGo",
    home_title: "Rolni tanlang",
    role_client: "Mijoz",
    role_master: "Usta",
    btn_categories: "Xizmatlar",
    btn_my_orders: "Buyurtmalar (usta)",
    categories_title: "Kategoriyalar",
    create_order: "Buyurtma yaratish",
    description: "Muammo tavsifi",
    address: "Manzil",
    send: "Yuborish",
    orders_title: "Yangi buyurtmalar",
    respond: "Javob berish",
    price: "Narx",
    comment: "Izoh",
    accept: "Qabul qilish",
    no_data: "Ma'lumot yo'q",
    select_category: "Kategoriyani tanlang"
  },
  uz_cyrl: {
    appName: "UstaGo",
    home_title: "Ролни танланг",
    role_client: "Мижоз",
    role_master: "Уста",
    btn_categories: "Хizmatлар",
    btn_my_orders: "Буюртмалар (уста)",
    categories_title: "Категориялар",
    create_order: "Буюртма яратиш",
    description: "Масала тавсифи",
    address: "Манзил",
    send: "Юбориш",
    orders_title: "Янги буюртмалар",
    respond: "Жавоб бериш",
    price: "Нарх",
    comment: "Изоҳ",
    accept: "Қабул қилиш",
    no_data: "Маълумот йўқ",
    select_category: "Категорияни танланг"
  }
};

const LocalizationContext = createContext();

export const LocalizationProvider = ({ children }) => {
  const [locale, setLocale] = useState('ru');

  const t = (key) => {
    return translations[locale] && translations[locale][key]
      ? translations[locale][key]
      : translations['ru'][key] || key;
  };

  return (
    <LocalizationContext.Provider value={{ locale, setLocale, t }}>
      {children}
    </LocalizationContext.Provider>
  );
};

export const useLocalization = () => useContext(LocalizationContext);
EOF

cat > mobile/src/api/mockApi.js <<'EOF'
import AsyncStorage from '@react-native-async-storage/async-storage';
import { v4 as uuidv4 } from 'uuid';

// Simple in-app mock API with AsyncStorage persistence
// Note: expo managed workflow may not include uuid; if running locally, run: npm install uuid

const STORAGE_KEY = 'Ustago:DATA_V1';

const defaultCategories = [
  { id: 'c1', name: 'Электрики', icon: '⚡' },
  { id: 'c2', name: 'Кондиционеры', icon: '❄️' },
  { id: 'c3', name: 'Газовики', icon: '🔥' },
  { id: 'c4', name: 'Холодильники', icon: '🧊' },
  { id: 'c5', name: 'Бытовая техника', icon: '🧺' },
  { id: 'c6', name: 'Сантехники', icon: '🚿' },
  { id: 'c7', name: 'Разнорабочие', icon: '🧱' },
  { id: 'c8', name: 'Прочие', icon: '🛠' }
];

let store = {
  categories: defaultCategories,
  orders: [],
  responses: []
};

async function load() {
  try {
    const raw = await AsyncStorage.getItem(STORAGE_KEY);
    if (raw) {
      store = JSON.parse(raw);
    }
  } catch (e) {
    console.warn('load error', e);
  }
}

async function save() {
  try {
    await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(store));
  } catch (e) {
    console.warn('save error', e);
  }
}

export async function initializeMockData() {
  // lazy init (do not await in some environments)
  await load();
  if (!store.categories || store.categories.length === 0) {
    store.categories = defaultCategories;
    await save();
  }
}

export async function getCategories() {
  await load();
  return store.categories;
}

export async function createOrder({ clientName, categoryId, description, address }) {
  await load();
  const order = {
    id: uuidv4 ? uuidv4() : String(Date.now()),
    clientName: clientName || 'Аноним',
    categoryId,
    description,
    address,
    status: 'waiting',
    createdAt: new Date().toISOString()
  };
  store.orders.unshift(order);
  await save();
  return order;
}

export async function getOrders({ status } = {}) {
  await load();
  if (!status) return store.orders;
  return store.orders.filter((o) => o.status === status);
}

export async function getOrderById(id) {
  await load();
  return store.orders.find((o) => o.id === id);
}

export async function addResponse(orderId, { masterName, price, comment }) {
  await load();
  const response = {
    id: uuidv4 ? uuidv4() : String(Date.now()),
    orderId,
    masterName,
    price,
    comment,
    createdAt: new Date().toISOString()
  };
  store.responses.push(response);
  await save();
  return response;
}

export async function getResponsesForOrder(orderId) {
  await load();
  return store.responses.filter((r) => r.orderId === orderId);
}

export async function acceptResponse(orderId, responseId) {
  await load();
  const order = store.orders.find((o) => o.id === orderId);
  if (!order) throw new Error('Order not found');
  order.status = 'in_progress';
  order.acceptedResponseId = responseId;
  await save();
  return order;
}

export async function completeOrder(orderId) {
  await load();
  const order = store.orders.find((o) => o.id === orderId);
  if (!order) throw new Error('Order not found');
  order.status = 'completed';
  await save();
  return order;
}
EOF

cat > mobile/src/screens/HomeScreen.js <<'EOF'
import React from 'react';
import { View, Text, Button, StyleSheet, Picker, Platform } from 'react-native';
import { useLocalization } from '../i18n';

export default function HomeScreen({ navigation }) {
  const { t, locale, setLocale } = useLocalization();

  return (
    <View style={styles.container}>
      <Text style={styles.title}>{t('home_title')}</Text>

      <View style={styles.btn}>
        <Button title={t('role_client')} onPress={() => navigation.navigate('Categories', { role: 'client' })} />
      </View>

      <View style={styles.btn}>
        <Button title={t('role_master')} onPress={() => navigation.navigate('MasterOrders')} />
      </View>

      <View style={{ marginTop: 20 }}>
        <Text style={{ marginBottom: 8 }}>Язык / Language / Til</Text>
        {Platform.OS === 'android' ? (
          <Picker selectedValue={locale} onValueChange={(v) => setLocale(v)}>
            <Picker.Item label="Русский" value="ru" />
            <Picker.Item label="English" value="en" />
            <Picker.Item label="O'zbek (lotin)" value="uz_lat" />
            <Picker.Item label="Ўзбек (кирил)" value="uz_cyrl" />
          </Picker>
        ) : (
          <>
            <Button title="Русский" onPress={() => setLocale('ru')} />
            <Button title="English" onPress={() => setLocale('en')} />
            <Button title="O'zbek (lotin)" onPress={() => setLocale('uz_lat')} />
            <Button title="Ўзбек (кирил)" onPress={() => setLocale('uz_cyrl')} />
          </>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, justifyContent: 'flex-start' },
  title: { fontSize: 20, fontWeight: 'bold', marginBottom: 20 },
  btn: { marginVertical: 8 }
});
EOF

cat > mobile/src/screens/CategoriesScreen.js <<'EOF'
import React, { useEffect, useState } from 'react';
import { View, Text, FlatList, TouchableOpacity, StyleSheet } from 'react-native';
import { getCategories } from '../api/mockApi';
import { useLocalization } from '../i18n';

export default function CategoriesScreen({ navigation, route }) {
  const { role } = route.params || {};
  const { t } = useLocalization();
  const [cats, setCats] = useState([]);

  useEffect(() => {
    (async () => {
      const c = await getCategories();
      setCats(c);
    })();
  }, []);

  return (
    <View style={{ flex: 1, padding: 16 }}>
      <Text style={styles.title}>{t('categories_title')}</Text>
      <FlatList
        data={cats}
        keyExtractor={(item) => item.id}
        renderItem={({ item }) => (
          <TouchableOpacity
            style={styles.item}
            onPress={() => navigation.navigate('CreateOrder', { categoryId: item.id, categoryName: item.name })}
          >
            <Text style={{ fontSize: 18 }}>{item.icon} {item.name}</Text>
          </TouchableOpacity>
        )}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: 18, fontWeight: 'bold', marginBottom: 12 },
  item: { padding: 12, borderBottomWidth: 1, borderBottomColor: '#eee' }
});
EOF

cat > mobile/src/screens/CreateOrderScreen.js <<'EOF'
import React, { useState } from 'react';
import { View, Text, TextInput, Button, StyleSheet, Alert } from 'react-native';
import { createOrder } from '../api/mockApi';
import { useLocalization } from '../i18n';

export default function CreateOrderScreen({ navigation, route }) {
  const { categoryId, categoryName } = route.params || {};
  const { t } = useLocalization();
  const [description, setDescription] = useState('');
  const [address, setAddress] = useState('');

  const submit = async () => {
    if (!description || !address) {
      Alert.alert('Ошибка', 'Заполните все поля');
      return;
    }
    await createOrder({ clientName: 'Клиент (demo)', categoryId, description, address });
    Alert.alert('Готово', 'Заявка создана');
    navigation.popToTop();
  };

  return (
    <View style={styles.container}>
      <Text style={styles.title}>{categoryName || t('select_category')}</Text>
      <TextInput style={styles.input} placeholder={t('description')} value={description} onChangeText={setDescription} />
      <TextInput style={styles.input} placeholder={t('address')} value={address} onChangeText={setAddress} />
      <Button title={t('send')} onPress={submit} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16 },
  title: { fontSize: 18, fontWeight: 'bold', marginBottom: 12 },
  input: { borderWidth: 1, borderColor: '#ddd', padding: 8, marginBottom: 12, borderRadius: 4 }
});
EOF

cat > mobile/src/screens/MasterOrdersScreen.js <<'EOF'
import React, { useEffect, useState } from 'react';
import { View, Text, FlatList, TouchableOpacity, StyleSheet } from 'react-native';
import { getOrders, getCategories } from '../api/mockApi';
import { useLocalization } from '../i18n';

export default function MasterOrdersScreen({ navigation }) {
  const { t } = useLocalization();
  const [orders, setOrders] = useState([]);
  const [categoriesMap, setCategoriesMap] = useState({});

  useEffect(() => {
    const load = async () => {
      const o = await getOrders({ status: 'waiting' });
      setOrders(o);
      const cats = await getCategories();
      const map = {};
      cats.forEach(c => (map[c.id] = c));
      setCategoriesMap(map);
    };
    load();
    const unsub = navigation.addListener('focus', load);
    return unsub;
  }, [navigation]);

  if (!orders.length) return (
    <View style={{flex:1, padding:16}}>
      <Text>{t('no_data')}</Text>
    </View>
  );

  return (
    <View style={{ flex:1 }}>
      <FlatList
        data={orders}
        keyExtractor={(i) => i.id}
        renderItem={({ item }) => (
          <TouchableOpacity style={styles.item} onPress={() => navigation.navigate('OrderDetail', { orderId: item.id })}>
            <Text style={{fontWeight:'bold'}}>{categoriesMap[item.categoryId]?.icon} {categoriesMap[item.categoryId]?.name}</Text>
            <Text>{item.description}</Text>
            <Text style={{color:'#666'}}>{item.address}</Text>
            <Text style={{color:'#999', fontSize:12}}>Создано: {new Date(item.createdAt).toLocaleString()}</Text>
          </TouchableOpacity>
        )}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  item: { padding: 12, borderBottomWidth:1, borderBottomColor:'#eee' }
});
EOF

cat > mobile/src/screens/OrderDetailScreen.js <<'EOF'
import React, { useEffect, useState } from 'react';
import { View, Text, Button, StyleSheet, TextInput, Alert } from 'react-native';
import { getOrderById, getResponsesForOrder, addResponse, acceptResponse } from '../api/mockApi';
import { useLocalization } from '../i18n';

export default function OrderDetailScreen({ route, navigation }) {
  const { orderId } = route.params;
  const { t } = useLocalization();
  const [order, setOrder] = useState(null);
  const [responses, setResponses] = useState([]);
  const [price, setPrice] = useState('');
  const [comment, setComment] = useState('');
  const [masterName, setMasterName] = useState('Demo Usta');

  useEffect(() => {
    (async () => {
      const o = await getOrderById(orderId);
      const r = await getResponsesForOrder(orderId);
      setOrder(o);
      setResponses(r);
    })();
  }, [orderId]);

  const sendResponse = async () => {
    if (!price) { Alert.alert('Ошибка','Укажите цену'); return; }
    await addResponse(orderId, { masterName, price, comment });
    Alert.alert('Готово','Отклик отправлен');
    navigation.goBack();
  };

  const onAccept = async (responseId) => {
    await acceptResponse(orderId, responseId);
    Alert.alert('Готово','Мастер выбран, статус изменён');
    navigation.popToTop();
  };

  if (!order) return <View style={{flex:1, padding:16}}><Text>{t('no_data')}</Text></View>;

  return (
    <View style={{flex:1, padding:16}}>
      <Text style={{fontWeight:'bold'}}>{order.description}</Text>
      <Text>{order.address}</Text>
      <Text style={{color:'#666'}}>Статус: {order.status}</Text>

      <View style={{marginTop:20}}>
        <Text style={{fontWeight:'bold', marginBottom:8}}>Откликнуться как мастер</Text>
        <TextInput placeholder={t('price')} keyboardType="numeric" style={styles.input} value={price} onChangeText={setPrice} />
        <TextInput placeholder={t('comment')} style={styles.input} value={comment} onChangeText={setComment} />
        <Button title={t('respond')} onPress={sendResponse} />
      </View>

      <View style={{marginTop:20}}>
        <Text style={{fontWeight:'bold'}}>Отклики</Text>
        {responses.map(r => (
          <View key={r.id} style={{padding:8, borderBottomWidth:1, borderBottomColor:'#eee'}}>
            <Text style={{fontWeight:'bold'}}>{r.masterName} — {r.price}</Text>
            <Text>{r.comment}</Text>
            <Button title={t('accept')} onPress={() => onAccept(r.id)} />
          </View>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  input: { borderWidth:1, borderColor:'#ddd', padding:8, marginBottom:8, borderRadius:4 }
});
EOF

cat > mobile/README.md <<'EOF'
# Mobile (Expo) — UstaGo prototype

Instructions: see top-level README. Install dependencies and run `expo start`.
EOF

# Backend
mkdir -p backend/src backend/prisma

cat > backend/package.json <<'EOF'
{
  "name": "ustago-backend",
  "version": "0.1.0",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "dev": "nodemon src/index.js",
    "prisma:migrate": "prisma migrate dev --name init",
    "prisma:generate": "prisma generate"
  },
  "dependencies": {
    "bcrypt": "^5.1.0",
    "cors": "^2.8.5",
    "dotenv": "^16.0.0",
    "express": "^4.18.2",
    "jsonwebtoken": "^9.0.0",
    "prisma": "^5.6.0",
    "@prisma/client": "^5.6.0"
  },
  "devDependencies": {
    "nodemon": "^2.0.22"
  }
}
EOF

cat > backend/prisma/schema.prisma <<'EOF'
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id        Int     @id @default(autoincrement())
  email     String  @unique
  password  String
  name      String?
  role      String  @default("client")
  rating    Float?  @default(0)
  createdAt DateTime @default(now())
}

model Category {
  id    Int    @id @default(autoincrement())
  name  String
  icon  String?
}

model Order {
  id                 Int      @id @default(autoincrement())
  clientId           Int
  categoryId         Int
  description        String
  address            String
  status             String   @default("waiting")
  createdAt          DateTime @default(now())
  acceptedResponseId Int?
}

model Response {
  id        Int      @id @default(autoincrement())
  orderId   Int
  masterId  Int
  price     Float
  comment   String?
  createdAt DateTime @default(now())
}
EOF

cat > backend/src/prismaClient.js <<'EOF'
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();
module.exports = prisma;
EOF

cat > backend/src/index.js <<'EOF'
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const app = express();
const prisma = require('./prismaClient');

app.use(cors());
app.use(express.json());

// Health
app.get('/health', (req, res) => res.json({ ok: true }));

// Categories
app.get('/categories', async (req, res) => {
  const cats = await prisma.category.findMany();
  res.json(cats);
});

// Orders (minimal)
app.post('/orders', async (req, res) => {
  const { clientId, categoryId, description, address } = req.body;
  const order = await prisma.order.create({ data: { clientId: clientId || 0, categoryId, description, address } });
  res.json(order);
});

app.get('/orders', async (req, res) => {
  const { status } = req.query;
  const where = {};
  if (status) where.status = status;
  const orders = await prisma.order.findMany({ where, orderBy: { createdAt: 'desc' } });
  res.json(orders);
});

// Responses
app.post('/orders/:orderId/responses', async (req, res) => {
  const orderId = parseInt(req.params.orderId, 10);
  const { masterId, price, comment } = req.body;
  const r = await prisma.response.create({ data: { orderId, masterId: masterId || 0, price: parseFloat(price), comment } });
  res.json(r);
});

app.get('/orders/:orderId/responses', async (req, res) => {
  const orderId = parseInt(req.params.orderId, 10);
  const list = await prisma.response.findMany({ where: { orderId } });
  res.json(list);
});

app.post('/orders/:orderId/accept', async (req, res) => {
  const orderId = parseInt(req.params.orderId, 10);
  const { responseId } = req.body;
  const order = await prisma.order.update({ where: { id: orderId }, data: { status: 'in_progress', acceptedResponseId: responseId } });
  res.json(order);
});

const port = process.env.PORT || 4000;
app.listen(port, () => console.log('Backend listening on', port));
EOF

cat > backend/seed.js <<'EOF'
const prisma = require('./src/prismaClient');

async function main() {
  const categories = [
    { name: 'Электрики', icon: '⚡' },
    { name: 'Кондиционеры', icon: '❄️' },
    { name: 'Газовики', icon: '🔥' },
    { name: 'Холодильники', icon: '🧊' },
    { name: 'Бытовая техника', icon: '🧺' },
    { name: 'Сантехники', icon: '🚿' },
    { name: 'Разнорабочие', icon: '🧱' },
    { name: 'Прочие', icon: '🛠' }
  ];

  for (const c of categories) {
    await prisma.category.upsert({ where: { name: c.name }, update: {}, create: c });
  }
  console.log('Seed finished');
}

main().catch(e => { console.error(e); process.exit(1); }).finally(() => prisma.$disconnect());
EOF

cat > backend/Dockerfile <<'EOF'
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install --production
COPY . .
CMD ["node", "src/index.js"]
EOF

cat > backend/.env.example <<'EOF'
DATABASE_URL=postgresql://ustago:ustago@localhost:5432/ustago_dev
JWT_SECRET=change-me
EOF

cat > backend/README.md <<'EOF'
# Backend — UstaGo (Express + Prisma)

Run locally using Docker Compose (top-level docker-compose.yml):

1. Copy `.env.example` to `.env` and adjust if needed.
2. Start services:
   docker-compose up --build
3. Enter backend container or run prisma migrate locally to create DB schema:
   docker-compose exec backend npx prisma migrate dev --name init
4. Seed categories:
   docker-compose exec backend node backend/seed.js

API endpoints (minimal):
- GET /health
- GET /categories
- POST /orders
- GET /orders?status=waiting
- POST /orders/:orderId/responses
- GET /orders/:orderId/responses
- POST /orders/:orderId/accept

Note: The mobile mockApi.js, screen files, and backend source files were provided and should be created exactly as in the scaffold.
EOF

echo "Файлы созданы."

# Initialize Git and push
echo "Инициализация git..."
git init
git add .
git commit -m "init: mobile prototype + backend scaffold (express + prisma + docker)"
git branch -M main

echo "Добавляю remote и пушу в $REPO_URL ..."
git remote add origin "$REPO_URL"

echo "Выполняется git push (будет запрошена ваша аутентификация при необходимости)..."
git push -u origin main

echo "Готово! Репозиторий запушен в $REPO_URL"

cat > POST_PUSH_INSTRUCTIONS.txt <<'EOF'
Дальше (локально, на вашей машине) вы можете:

1) Запустить backend + БД (нужен Docker):
   docker compose up --build -d

2) Создать миграции Prisma и применить (в контейнере backend):
   docker compose exec backend npx prisma generate
   docker compose exec backend npx prisma migrate dev --name init

3) Запустить seed для категорий:
   docker compose exec backend node backend/seed.js

4) Запуск мобильного прототипа:
   cd mobile
   npm install
   npx expo start
   (затем откройте Expo Go на телефоне или эмулятор)

Если при пуше GitHub запросил Personal Access Token (PAT), используйте PAT как пароль (если у вас включена двухфакторная аутентификация).
EOF

echo
echo "Готово. Откройте репозиторий на GitHub чтобы убедиться, что файлы появились."
echo "Я также создал файл POST_PUSH_INSTRUCTIONS.txt с дальнейшими командами."
EOF