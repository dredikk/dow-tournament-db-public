--
-- PostgreSQL database dump
--

\restrict qzNhvVVAAKWbwsNFqU0FmexJihT4DOc2V7A9EgmhS5jJVnVf2XMl7RocFRwujUr

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "dredikk";
--
-- Name: dredikk; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "dredikk" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'C';


\unrestrict qzNhvVVAAKWbwsNFqU0FmexJihT4DOc2V7A9EgmhS5jJVnVf2XMl7RocFRwujUr
\connect "dredikk"
\restrict qzNhvVVAAKWbwsNFqU0FmexJihT4DOc2V7A9EgmhS5jJVnVf2XMl7RocFRwujUr

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: game; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.game (
    game_id bigint NOT NULL,
    series_id bigint NOT NULL,
    game_no smallint NOT NULL,
    map_id bigint NOT NULL,
    race_a_id bigint NOT NULL,
    race_b_id bigint NOT NULL,
    winner_side character(1) NOT NULL,
    duration_sec integer NOT NULL,
    CONSTRAINT ck_game_duration CHECK ((duration_sec > 0)),
    CONSTRAINT ck_game_number CHECK (((game_no >= 1) AND (game_no <= 5))),
    CONSTRAINT ck_game_winner CHECK ((winner_side = ANY (ARRAY['A'::bpchar, 'B'::bpchar])))
);


--
-- Name: game_game_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.game ALTER COLUMN game_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.game_game_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: map; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.map (
    map_id bigint NOT NULL,
    name text NOT NULL,
    CONSTRAINT ck_map_name CHECK ((TRIM(BOTH FROM name) <> ''::text))
);


--
-- Name: map_map_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.map ALTER COLUMN map_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.map_map_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: participant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.participant (
    tournament_id bigint NOT NULL,
    player_id bigint NOT NULL,
    place smallint NOT NULL,
    prize_rub numeric(10,2) DEFAULT 0 NOT NULL,
    CONSTRAINT ck_participant_place CHECK ((place = ANY (ARRAY[1, 2, 3, 5, 9]))),
    CONSTRAINT ck_participant_prize CHECK ((prize_rub >= (0)::numeric))
);


--
-- Name: player; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.player (
    player_id bigint NOT NULL,
    nickname text NOT NULL,
    country_code text NOT NULL,
    registered_date date DEFAULT CURRENT_DATE NOT NULL,
    clan text,
    CONSTRAINT ck_player_clan CHECK (((length(TRIM(BOTH FROM clan)) >= 2) AND (length(TRIM(BOTH FROM clan)) <= 12))),
    CONSTRAINT ck_player_country CHECK ((country_code ~ '^[A-Z]{2}$'::text)),
    CONSTRAINT ck_player_name CHECK (((length(TRIM(BOTH FROM nickname)) >= 2) AND (length(TRIM(BOTH FROM nickname)) <= 32)))
);


--
-- Name: player_player_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.player ALTER COLUMN player_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.player_player_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: race; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.race (
    race_id bigint NOT NULL,
    name text NOT NULL,
    CONSTRAINT ck_race_name CHECK ((TRIM(BOTH FROM name) <> ''::text))
);


--
-- Name: race_race_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.race ALTER COLUMN race_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.race_race_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: series; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.series (
    series_id bigint NOT NULL,
    tournament_id bigint NOT NULL,
    player_a_id bigint NOT NULL,
    player_b_id bigint NOT NULL,
    round_no smallint NOT NULL,
    slot_no smallint NOT NULL,
    best_of smallint NOT NULL,
    CONSTRAINT ck_series_format CHECK ((best_of = ANY (ARRAY[1, 3, 5]))),
    CONSTRAINT ck_series_players CHECK ((player_a_id <> player_b_id)),
    CONSTRAINT ck_series_round CHECK ((((round_no >= 1) AND (round_no <= 4)) AND ((slot_no >= 1) AND ((slot_no)::double precision <= power((2)::double precision, ((4 - round_no))::double precision)))))
);


--
-- Name: series_series_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.series ALTER COLUMN series_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.series_series_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tournament; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tournament (
    tournament_id bigint NOT NULL,
    title text NOT NULL,
    event_date date NOT NULL,
    organizer text NOT NULL,
    is_online boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_tournament_text CHECK (((TRIM(BOTH FROM title) <> ''::text) AND (TRIM(BOTH FROM organizer) <> ''::text)))
);


--
-- Name: tournament_tournament_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tournament ALTER COLUMN tournament_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tournament_tournament_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: game; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.game (game_id, series_id, game_no, map_id, race_a_id, race_b_id, winner_side, duration_sec) FROM stdin;
1	1	1	12	3	6	B	2032
2	2	1	18	3	8	B	1643
3	3	1	7	8	1	A	1732
4	4	1	6	9	5	B	1263
5	5	1	16	7	8	A	1917
6	6	1	2	2	5	B	1498
7	7	1	9	3	1	B	2248
8	8	1	13	5	5	B	2026
9	9	1	2	9	5	A	1579
10	9	2	16	5	2	B	1274
11	9	3	8	3	3	A	1033
12	10	1	14	1	9	B	946
13	10	2	11	3	5	A	2209
14	10	3	8	4	2	A	434
15	11	1	20	5	3	B	451
16	11	2	5	4	3	A	574
17	11	3	2	1	4	A	1235
18	12	1	19	6	4	B	1080
19	12	2	18	1	8	B	1043
20	13	1	8	3	9	B	297
21	13	2	3	1	4	A	2039
22	13	3	13	3	8	B	1899
23	14	1	14	6	8	A	521
24	14	2	6	2	2	A	529
25	15	1	4	2	6	B	1680
26	15	2	9	3	1	A	1423
27	15	3	5	2	2	B	387
28	15	4	14	8	7	A	278
29	15	5	18	3	4	B	254
30	16	1	17	6	8	A	1096
31	17	1	11	4	1	A	1941
32	18	1	1	5	1	A	388
33	19	1	5	7	2	B	1936
34	20	1	13	2	8	B	1447
35	21	1	16	7	8	A	1166
36	22	1	14	9	5	A	395
37	23	1	9	2	6	B	626
38	24	1	13	6	1	A	936
39	24	2	16	1	8	B	1784
40	24	3	4	6	4	B	2307
41	25	1	9	2	8	A	663
42	25	2	7	9	3	B	673
43	25	3	12	8	5	B	757
44	26	1	18	5	4	A	2240
45	26	2	11	1	3	B	1736
46	26	3	15	9	5	A	1029
47	27	1	12	2	6	B	1470
48	27	2	11	7	4	B	542
49	28	1	5	2	8	B	2218
50	28	2	8	3	5	B	1974
51	29	1	15	2	9	A	760
52	29	2	4	5	3	A	2172
53	30	1	12	6	1	A	1683
54	30	2	17	7	9	B	352
55	30	3	13	3	3	B	206
56	30	4	7	6	8	A	1930
57	30	5	8	5	8	B	803
58	31	1	2	1	4	B	1991
59	32	1	8	6	5	A	650
60	33	1	11	5	4	B	1513
61	34	1	7	5	5	A	1541
62	35	1	16	3	1	A	528
63	36	1	4	9	5	A	228
64	37	1	6	9	4	B	195
65	38	1	3	4	2	A	2180
66	39	1	6	5	1	A	1117
67	39	2	3	2	2	A	788
68	40	1	18	6	2	B	2171
69	40	2	7	8	9	A	1367
70	40	3	10	3	8	A	1145
71	41	1	14	1	1	A	2399
72	41	2	6	1	1	B	2065
73	41	3	18	4	7	A	2044
74	42	1	18	2	1	A	1831
75	42	2	6	2	3	A	331
76	43	1	16	1	6	A	1861
77	43	2	1	5	6	A	1076
78	44	1	14	2	4	A	291
79	44	2	13	8	4	A	1827
80	45	1	7	1	6	A	2337
81	45	2	17	9	5	A	480
82	45	3	10	3	9	A	1851
83	46	1	2	5	6	A	783
84	47	1	2	1	2	B	1241
85	48	1	9	9	9	B	1740
86	49	1	5	7	1	B	875
87	50	1	11	3	6	B	589
88	51	1	11	1	1	A	948
89	52	1	18	2	2	B	790
90	53	1	1	3	3	A	1666
91	54	1	7	2	1	B	2210
92	54	2	9	1	5	B	2315
93	55	1	1	9	1	B	266
94	55	2	6	9	9	B	1099
95	56	1	5	9	8	A	2232
96	56	2	15	5	6	A	2164
97	57	1	8	2	2	B	546
98	57	2	5	3	2	B	1805
99	58	1	5	7	1	A	2289
100	58	2	6	1	6	A	1543
101	59	1	18	5	5	B	2391
102	59	2	8	1	1	B	1386
103	60	1	12	6	8	A	1766
104	60	2	20	8	7	A	1077
105	60	3	19	1	7	A	666
106	61	1	2	4	6	A	1446
107	62	1	1	4	7	B	876
108	63	1	13	2	2	A	1867
109	64	1	19	2	6	B	1347
110	65	1	8	2	8	B	418
111	66	1	20	7	5	A	242
112	67	1	6	2	2	A	744
113	68	1	10	5	7	A	2164
114	69	1	12	3	2	A	757
115	69	2	20	1	8	B	2098
116	69	3	10	7	2	B	1062
117	70	1	8	5	6	A	359
118	70	2	7	9	9	B	2377
119	70	3	14	9	3	B	438
120	71	1	11	7	2	A	1325
121	71	2	14	9	4	B	1968
122	71	3	3	7	6	B	338
123	72	1	15	4	1	B	2370
124	72	2	20	2	1	B	1815
125	73	1	19	9	7	A	1452
126	73	2	8	2	6	A	1631
127	74	1	15	7	8	A	305
128	74	2	11	5	2	B	800
129	74	3	16	7	1	A	1362
130	75	1	9	6	3	A	1149
131	75	2	19	4	2	A	1223
132	75	3	1	2	7	A	2197
133	76	1	14	8	8	A	460
134	77	1	16	8	4	A	1484
135	78	1	17	8	9	B	1767
136	79	1	5	8	8	A	1880
137	80	1	8	4	6	B	222
138	81	1	7	9	7	B	1654
139	82	1	16	6	2	B	1892
140	83	1	18	9	6	A	239
141	84	1	15	7	3	A	1765
142	84	2	9	9	2	B	1431
143	84	3	6	7	6	A	1092
144	85	1	14	5	9	A	859
145	85	2	4	3	9	A	545
146	86	1	9	3	8	B	1321
147	86	2	17	8	3	A	1840
148	86	3	14	9	7	B	253
149	87	1	19	2	5	A	447
150	87	2	12	6	6	A	964
151	88	1	1	2	4	B	2003
152	88	2	17	4	7	A	1851
153	88	3	19	4	1	B	246
154	89	1	10	9	4	A	2390
155	89	2	20	8	9	B	1407
156	89	3	8	5	4	B	465
157	90	1	20	9	1	B	801
158	90	2	11	3	2	B	2276
159	90	3	6	1	2	B	909
160	91	1	3	9	5	A	243
161	92	1	15	3	3	B	655
162	93	1	16	4	6	B	2392
163	94	1	16	3	9	B	434
164	95	1	19	5	7	A	1745
165	96	1	3	9	5	B	1576
166	97	1	15	8	2	A	199
167	98	1	11	8	7	B	2230
168	99	1	9	7	3	B	2378
169	99	2	18	1	3	B	2324
170	100	1	11	7	3	A	2297
171	100	2	14	5	8	A	1318
172	101	1	4	3	9	B	1592
173	101	2	8	1	1	B	331
174	102	1	8	8	3	A	256
175	102	2	15	1	5	A	517
176	103	1	19	5	6	A	1309
177	103	2	9	1	2	A	464
178	104	1	20	7	4	A	629
179	104	2	14	4	3	B	2341
180	104	3	1	6	9	B	741
181	105	1	18	6	7	B	786
182	105	2	4	8	3	B	2367
183	105	3	7	3	8	A	597
184	105	4	6	3	2	A	1930
185	105	5	9	6	3	A	1312
186	106	1	17	2	4	B	1989
187	107	1	6	1	6	A	1338
188	108	1	13	7	8	A	1467
189	109	1	17	8	5	A	240
190	110	1	18	1	7	A	1799
191	111	1	2	6	4	B	1341
192	112	1	16	6	2	B	1558
193	113	1	13	1	7	B	874
194	114	1	10	7	4	B	1257
195	114	2	7	3	3	B	1114
196	115	1	14	4	2	A	226
197	115	2	15	4	3	B	1050
198	115	3	8	2	2	B	1089
199	116	1	6	6	1	A	1889
200	116	2	11	4	6	B	2260
201	116	3	16	2	8	A	768
202	117	1	2	7	3	A	800
203	117	2	5	6	8	B	1436
204	117	3	13	6	1	A	1277
205	118	1	7	1	9	B	580
206	118	2	3	9	8	B	960
207	119	1	3	9	5	A	1390
208	119	2	7	2	4	A	867
209	120	1	4	1	6	A	680
210	120	2	5	1	1	B	1882
211	120	3	8	9	6	A	306
212	120	4	18	2	6	A	734
213	121	1	2	4	6	A	1799
214	122	1	16	7	1	A	456
215	123	1	9	6	3	A	1663
216	124	1	9	5	8	B	2025
217	125	1	7	5	6	A	691
218	126	1	14	5	9	B	1152
219	127	1	4	3	9	B	677
220	128	1	1	9	1	A	1475
221	129	1	1	4	5	A	399
222	129	2	18	9	7	B	1443
223	129	3	19	8	5	A	774
224	130	1	1	7	7	A	808
225	130	2	9	8	8	B	251
226	130	3	13	9	1	A	1854
227	131	1	20	1	2	A	1944
228	131	2	16	7	5	B	820
229	131	3	3	1	8	A	1637
230	132	1	1	1	6	B	1224
231	132	2	5	2	6	A	1936
232	132	3	15	4	6	A	1590
233	133	1	17	1	1	A	2025
234	133	2	15	8	4	A	276
235	134	1	11	9	8	B	448
236	134	2	20	8	9	A	912
237	134	3	4	6	6	A	573
238	135	1	20	7	3	A	1756
239	135	2	16	3	5	B	407
240	135	3	1	6	7	B	1461
241	135	4	18	4	2	A	1359
242	135	5	15	1	6	A	357
243	136	1	16	9	5	B	2131
244	137	1	16	6	9	B	2372
245	138	1	18	6	7	A	1350
246	139	1	5	2	9	A	895
247	140	1	2	3	6	B	1814
248	141	1	19	9	8	B	954
249	142	1	18	6	5	A	2388
250	143	1	3	1	7	A	930
251	144	1	11	4	9	B	258
252	144	2	19	9	4	A	2361
253	144	3	9	4	2	B	1433
254	145	1	18	9	7	B	286
255	145	2	4	6	5	B	2296
256	146	1	11	5	3	A	797
257	146	2	18	8	2	B	1394
258	146	3	5	5	3	B	1330
259	147	1	18	4	8	A	684
260	147	2	7	8	3	B	2006
261	147	3	5	6	4	A	1429
262	148	1	9	2	8	B	768
263	148	2	10	2	7	A	1222
264	148	3	16	2	5	A	788
265	149	1	11	8	8	B	1034
266	149	2	12	2	3	A	315
267	149	3	4	3	2	A	1702
268	150	1	5	6	7	A	1009
269	150	2	6	8	1	A	2238
270	150	3	20	9	8	B	1406
271	150	4	10	5	5	B	2080
272	150	5	11	8	7	B	561
273	151	1	13	1	3	B	414
274	152	1	8	7	5	B	1272
275	153	1	3	2	6	B	1081
276	154	1	4	4	4	A	1845
277	155	1	5	3	9	B	1061
278	156	1	4	5	7	A	586
279	157	1	5	8	9	B	1217
280	158	1	17	8	2	A	1482
281	159	1	11	2	9	A	976
282	159	2	16	9	6	A	1345
283	160	1	12	7	1	A	2057
284	160	2	2	7	7	B	1917
285	160	3	10	1	1	B	1202
286	161	1	10	8	3	A	1244
287	161	2	15	3	9	B	529
288	161	3	19	3	7	B	820
289	162	1	18	6	5	A	556
290	162	2	12	9	4	A	717
291	163	1	20	9	2	B	1726
292	163	2	10	9	7	A	830
293	163	3	18	5	9	A	1127
294	164	1	4	8	4	B	1227
295	164	2	2	3	8	B	1039
296	165	1	10	6	8	B	553
297	165	2	20	2	2	A	2327
298	165	3	12	1	9	B	413
299	165	4	6	1	2	B	2113
300	166	1	10	5	4	A	1143
301	167	1	13	6	9	B	1604
302	168	1	20	1	7	B	2309
303	169	1	18	7	3	A	1548
304	170	1	5	1	3	B	656
305	171	1	2	4	6	B	603
306	172	1	2	1	7	A	1104
307	173	1	20	6	8	A	472
308	174	1	13	1	2	A	2056
309	174	2	14	6	4	B	1324
310	174	3	3	8	6	B	1357
311	175	1	13	1	1	B	766
312	175	2	15	7	6	A	428
313	175	3	4	8	5	B	2067
314	176	1	20	8	3	A	2127
315	176	2	4	6	6	B	1173
316	176	3	1	4	8	B	1634
317	177	1	3	2	4	A	292
318	177	2	5	3	9	A	808
319	178	1	1	3	2	B	1420
320	178	2	4	5	8	A	2200
321	178	3	20	4	4	A	1034
322	179	1	15	8	5	A	1701
323	179	2	4	9	9	B	230
324	179	3	2	1	6	A	396
325	180	1	17	3	4	A	375
326	180	2	3	9	7	A	943
327	180	3	19	5	2	B	2022
328	180	4	2	9	1	B	1286
329	180	5	1	9	6	A	1303
330	181	1	15	8	2	A	1481
331	182	1	3	8	2	A	878
332	183	1	2	4	6	A	534
333	184	1	17	8	1	B	2316
334	185	1	8	4	6	B	1713
335	186	1	9	1	8	B	1723
336	187	1	20	7	8	B	669
337	188	1	4	9	9	B	1298
338	189	1	9	5	7	A	1629
339	189	2	15	6	3	B	1038
340	189	3	12	5	5	B	929
341	190	1	2	6	2	B	215
342	190	2	20	2	4	B	1292
343	191	1	5	4	4	B	1824
344	191	2	8	5	6	A	532
345	191	3	13	6	2	B	1281
346	192	1	12	8	2	B	731
347	192	2	9	4	7	B	1256
348	193	1	2	5	8	A	924
349	193	2	20	7	6	B	2057
350	193	3	14	7	9	A	205
351	194	1	16	4	3	B	573
352	194	2	18	5	7	A	1189
353	194	3	5	7	8	B	1030
354	195	1	20	5	6	A	1387
355	195	2	7	1	6	B	2191
356	195	3	13	2	6	B	1148
357	195	4	18	9	7	B	1421
358	196	1	1	7	7	A	2054
359	197	1	12	8	6	A	587
360	198	1	11	2	9	A	610
361	199	1	4	3	3	A	1574
362	200	1	2	1	9	B	1140
363	201	1	19	3	4	B	1285
364	202	1	19	3	5	A	497
365	203	1	10	4	2	A	972
366	204	1	19	4	9	A	605
367	204	2	20	9	1	A	1750
368	205	1	11	5	4	B	2397
369	205	2	7	5	8	B	306
370	206	1	15	9	2	B	1007
371	206	2	17	5	2	A	2290
372	206	3	9	3	9	B	1214
373	207	1	17	7	3	B	1355
374	207	2	8	8	2	B	540
375	208	1	13	6	1	B	1263
376	208	2	1	3	1	B	1748
377	209	1	20	8	4	B	2280
378	209	2	6	7	5	B	2269
379	210	1	8	1	1	A	390
380	210	2	16	4	6	B	1524
381	210	3	4	1	9	B	1311
382	210	4	10	8	1	A	1060
383	210	5	20	8	6	B	1861
384	211	1	3	9	8	B	509
385	212	1	8	6	3	B	772
386	213	1	14	6	2	A	1912
387	214	1	6	7	5	B	1168
388	215	1	8	3	7	B	2025
389	216	1	15	8	4	A	654
390	217	1	17	7	9	B	710
391	218	1	6	1	8	B	701
392	219	1	2	1	3	B	578
393	219	2	15	7	2	B	847
394	220	1	20	3	9	A	1557
395	220	2	6	5	6	B	681
396	220	3	19	7	6	B	830
397	221	1	18	4	4	B	2285
398	221	2	4	8	1	B	1162
399	222	1	14	1	2	B	1221
400	222	2	1	3	7	B	1574
401	223	1	14	8	2	B	494
402	223	2	6	8	7	A	1543
403	223	3	15	1	2	A	1009
404	224	1	4	7	5	B	694
405	224	2	19	6	4	A	632
406	224	3	6	4	4	B	396
407	225	1	18	5	1	B	2235
408	225	2	4	8	1	B	810
409	225	3	9	3	6	A	774
410	225	4	10	4	5	B	1256
411	226	1	1	6	5	A	1326
412	227	1	13	6	7	A	1423
413	228	1	1	8	1	B	1319
414	229	1	19	1	8	A	1750
415	230	1	7	7	9	A	1575
416	231	1	8	5	9	A	602
417	232	1	9	1	9	A	2177
418	233	1	17	2	3	B	1385
419	234	1	18	9	4	B	2054
420	234	2	15	2	4	A	605
421	234	3	2	6	5	A	959
422	235	1	4	8	4	B	484
423	235	2	2	8	6	A	245
424	235	3	7	2	1	A	569
425	236	1	4	5	2	A	2353
426	236	2	14	2	3	A	486
427	237	1	3	1	2	A	2092
428	237	2	17	5	4	B	458
429	237	3	14	5	8	B	1368
430	238	1	13	5	1	A	1895
431	238	2	10	1	7	A	1642
432	239	1	5	1	1	A	733
433	239	2	13	3	4	B	518
434	239	3	16	1	4	B	2265
435	240	1	17	3	5	A	2257
436	240	2	13	6	7	B	1977
437	240	3	1	2	6	B	995
438	240	4	8	5	3	B	706
439	241	1	10	4	7	A	1583
440	242	1	17	9	7	B	321
441	243	1	3	5	8	B	1748
442	244	1	8	3	3	A	1180
443	245	1	12	2	2	B	702
444	246	1	4	2	5	A	1964
445	247	1	13	6	8	B	1668
446	248	1	13	7	7	A	1892
447	249	1	14	9	4	B	816
448	249	2	16	5	9	A	731
449	249	3	18	9	3	A	1647
450	250	1	20	2	1	A	1681
451	250	2	2	7	1	B	721
452	250	3	6	7	4	A	2321
453	251	1	6	9	8	A	250
454	251	2	19	2	1	B	2092
455	251	3	1	2	3	A	792
456	252	1	16	8	1	B	1360
457	252	2	4	1	4	B	875
458	253	1	12	9	7	A	1080
459	253	2	15	8	5	B	1084
460	253	3	19	6	2	A	2068
461	254	1	16	9	1	B	934
462	254	2	18	1	9	B	1724
463	255	1	10	3	9	B	1258
464	255	2	1	3	4	A	1992
465	255	3	7	2	6	A	957
466	255	4	12	1	8	B	1600
467	255	5	11	3	1	A	2385
468	256	1	15	9	7	A	1773
469	257	1	16	4	7	A	2250
470	258	1	11	7	4	A	905
471	259	1	2	7	1	B	2085
472	260	1	14	5	5	A	1527
473	261	1	5	2	9	A	1313
474	262	1	9	9	6	A	1368
475	263	1	16	6	4	A	2017
476	264	1	6	4	6	A	1064
477	264	2	15	8	1	B	2191
478	264	3	4	3	1	A	268
479	265	1	16	1	2	A	613
480	265	2	14	5	3	A	1411
481	266	1	13	1	1	A	2237
482	266	2	10	9	1	B	1726
483	266	3	20	7	4	A	1482
484	267	1	14	5	9	A	891
485	267	2	20	4	7	B	2032
486	267	3	13	3	2	B	950
487	268	1	9	9	7	B	1430
488	268	2	14	6	3	A	521
489	268	3	8	9	5	A	338
490	269	1	9	7	1	B	2169
491	269	2	7	1	9	B	1712
492	270	1	10	9	9	A	1366
493	270	2	4	1	1	B	1195
494	270	3	12	5	9	B	2192
495	270	4	1	4	3	A	1337
496	270	5	13	3	8	A	1015
497	271	1	15	5	5	A	1998
498	272	1	11	2	3	A	2105
499	273	1	17	3	2	A	290
500	274	1	16	3	8	B	1786
501	275	1	20	6	1	B	349
502	276	1	13	6	9	B	508
503	277	1	19	2	6	A	1572
504	278	1	18	8	7	A	1994
505	279	1	4	8	7	B	1263
506	279	2	9	9	5	B	1168
507	280	1	15	3	9	B	1211
508	280	2	6	4	9	A	573
509	280	3	9	1	2	B	1563
510	281	1	9	3	3	A	365
511	281	2	19	8	4	B	991
512	281	3	11	1	4	A	1264
513	282	1	14	1	1	A	1988
514	282	2	1	4	8	A	2333
515	283	1	13	8	9	A	2053
516	283	2	20	6	4	A	2353
517	284	1	3	7	2	A	1228
518	284	2	19	6	8	B	1792
519	284	3	17	4	8	A	1347
520	285	1	20	9	4	B	1901
521	285	2	15	5	1	A	1994
522	285	3	10	5	6	B	362
523	285	4	13	9	9	B	2236
524	286	1	2	3	5	B	1611
525	287	1	17	4	2	A	2373
526	288	1	11	3	9	A	248
527	289	1	18	5	7	B	206
528	290	1	2	8	6	A	2143
529	291	1	5	8	7	B	1401
530	292	1	11	2	4	A	1140
531	293	1	6	1	4	A	661
532	294	1	4	4	3	A	835
533	294	2	8	8	4	A	1999
534	295	1	10	2	9	A	805
535	295	2	17	2	2	B	616
536	295	3	18	2	7	A	327
537	296	1	17	7	7	B	1948
538	296	2	3	5	9	A	1033
539	296	3	16	3	5	B	619
540	297	1	16	4	9	B	358
541	297	2	12	5	9	A	1157
542	297	3	1	2	8	B	239
543	298	1	15	4	5	B	1784
544	298	2	12	8	8	A	2349
545	298	3	14	6	8	B	908
546	299	1	5	9	7	B	533
547	299	2	20	9	6	B	353
548	300	1	2	7	3	A	1709
549	300	2	4	8	8	B	465
550	300	3	7	7	3	B	1243
551	300	4	3	6	9	B	2238
\.


--
-- Data for Name: map; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.map (map_id, name) FROM stdin;
1	Blood River
2	Battle Marshes
3	Meeting of Minds
4	Fallen City
5	Outer Reaches
6	Fata Morga
7	Titan's Fall
8	Tranquility's End
9	Quest's Triumph
10	Deadly Fun Archeology
11	Quests of Seth
12	Shrine of Excellion
13	Moonbase
14	Fatamorgana Ridge
15	Ash Valley
16	Dust Plains
17	North Gate
18	Badlands
19	Steel Bridge
20	Silent Pass
\.


--
-- Data for Name: participant; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.participant (tournament_id, player_id, place, prize_rub) FROM stdin;
1	27	9	0.00
1	24	9	0.00
1	31	9	0.00
1	28	9	0.00
1	36	9	0.00
1	17	9	0.00
1	12	9	0.00
1	7	9	0.00
1	45	5	0.00
1	47	5	0.00
1	11	5	0.00
1	21	5	0.00
1	30	3	0.00
1	4	3	0.00
1	19	2	300.00
1	41	1	700.00
2	32	9	0.00
2	8	9	0.00
2	44	9	0.00
2	35	9	0.00
2	3	9	0.00
2	22	9	0.00
2	24	9	0.00
2	17	9	0.00
2	11	5	0.00
2	41	5	0.00
2	23	5	0.00
2	4	5	0.00
2	5	3	0.00
2	21	3	0.00
2	39	2	600.00
2	33	1	1400.00
3	37	9	0.00
3	38	9	0.00
3	5	9	0.00
3	45	9	0.00
3	23	9	0.00
3	19	9	0.00
3	9	9	0.00
3	22	9	0.00
3	39	5	0.00
3	16	5	0.00
3	36	5	0.00
3	6	5	0.00
3	2	3	0.00
3	13	3	0.00
3	27	2	900.00
3	30	1	2100.00
4	49	9	0.00
4	22	9	0.00
4	26	9	0.00
4	28	9	0.00
4	24	9	0.00
4	30	9	0.00
4	17	9	0.00
4	2	9	0.00
4	25	5	0.00
4	43	5	0.00
4	10	5	0.00
4	40	5	0.00
4	46	3	0.00
4	47	3	0.00
4	32	2	1200.00
4	12	1	2800.00
5	40	9	0.00
5	12	9	0.00
5	20	9	0.00
5	33	9	0.00
5	31	9	0.00
5	7	9	0.00
5	14	9	0.00
5	5	9	0.00
5	48	5	0.00
5	8	5	0.00
5	24	5	0.00
5	30	5	0.00
5	38	3	0.00
5	29	3	0.00
5	22	2	1500.00
5	41	1	3500.00
6	45	9	0.00
6	43	9	0.00
6	25	9	0.00
6	7	9	0.00
6	31	9	0.00
6	9	9	0.00
6	12	9	0.00
6	17	9	0.00
6	21	5	0.00
6	11	5	0.00
6	19	5	0.00
6	18	5	0.00
6	42	3	0.00
6	46	3	0.00
6	34	2	1800.00
6	2	1	4200.00
7	2	9	0.00
7	49	9	0.00
7	35	9	0.00
7	39	9	0.00
7	16	9	0.00
7	40	9	0.00
7	37	9	0.00
7	22	9	0.00
7	21	5	0.00
7	48	5	0.00
7	18	5	0.00
7	28	5	0.00
7	13	3	0.00
7	43	3	0.00
7	20	2	2100.00
7	17	1	4900.00
8	39	9	0.00
8	25	9	0.00
8	34	9	0.00
8	36	9	0.00
8	42	9	0.00
8	44	9	0.00
8	28	9	0.00
8	12	9	0.00
8	38	5	0.00
8	35	5	0.00
8	1	5	0.00
8	48	5	0.00
8	16	3	0.00
8	13	3	0.00
8	8	2	2400.00
8	5	1	5600.00
9	46	9	0.00
9	22	9	0.00
9	23	9	0.00
9	49	9	0.00
9	12	9	0.00
9	35	9	0.00
9	38	9	0.00
9	33	9	0.00
9	19	5	0.00
9	47	5	0.00
9	27	5	0.00
9	8	5	0.00
9	17	3	0.00
9	31	3	0.00
9	39	2	2700.00
9	34	1	6300.00
10	28	9	0.00
10	34	9	0.00
10	8	9	0.00
10	9	9	0.00
10	7	9	0.00
10	15	9	0.00
10	2	9	0.00
10	27	9	0.00
10	44	5	0.00
10	24	5	0.00
10	42	5	0.00
10	17	5	0.00
10	39	3	0.00
10	11	3	0.00
10	12	2	3000.00
10	38	1	7000.00
11	42	9	0.00
11	33	9	0.00
11	23	9	0.00
11	36	9	0.00
11	5	9	0.00
11	20	9	0.00
11	41	9	0.00
11	1	9	0.00
11	35	5	0.00
11	10	5	0.00
11	34	5	0.00
11	48	5	0.00
11	21	3	0.00
11	37	3	0.00
11	9	2	3300.00
11	22	1	7700.00
12	36	9	0.00
12	31	9	0.00
12	10	9	0.00
12	3	9	0.00
12	17	9	0.00
12	1	9	0.00
12	24	9	0.00
12	32	9	0.00
12	12	5	0.00
12	40	5	0.00
12	16	5	0.00
12	20	5	0.00
12	28	3	0.00
12	35	3	0.00
12	49	2	3600.00
12	13	1	8400.00
13	14	9	0.00
13	47	9	0.00
13	12	9	0.00
13	44	9	0.00
13	37	9	0.00
13	49	9	0.00
13	33	9	0.00
13	30	9	0.00
13	18	5	0.00
13	26	5	0.00
13	31	5	0.00
13	17	5	0.00
13	21	3	0.00
13	19	3	0.00
13	23	2	3900.00
13	28	1	9100.00
14	18	9	0.00
14	9	9	0.00
14	14	9	0.00
14	26	9	0.00
14	34	9	0.00
14	31	9	0.00
14	20	9	0.00
14	6	9	0.00
14	24	5	0.00
14	45	5	0.00
14	7	5	0.00
14	41	5	0.00
14	21	3	0.00
14	3	3	0.00
14	39	2	4200.00
14	33	1	9800.00
15	14	9	0.00
15	41	9	0.00
15	7	9	0.00
15	27	9	0.00
15	5	9	0.00
15	19	9	0.00
15	40	9	0.00
15	30	9	0.00
15	15	5	0.00
15	34	5	0.00
15	2	5	0.00
15	4	5	0.00
15	22	3	0.00
15	49	3	0.00
15	6	2	4500.00
15	16	1	10500.00
16	45	9	0.00
16	34	9	0.00
16	23	9	0.00
16	24	9	0.00
16	37	9	0.00
16	25	9	0.00
16	44	9	0.00
16	42	9	0.00
16	17	5	0.00
16	26	5	0.00
16	28	5	0.00
16	14	5	0.00
16	1	3	0.00
16	15	3	0.00
16	20	2	4800.00
16	36	1	11200.00
17	7	9	0.00
17	2	9	0.00
17	41	9	0.00
17	21	9	0.00
17	10	9	0.00
17	25	9	0.00
17	14	9	0.00
17	35	9	0.00
17	18	5	0.00
17	16	5	0.00
17	44	5	0.00
17	42	5	0.00
17	29	3	0.00
17	45	3	0.00
17	37	2	5100.00
17	19	1	11900.00
18	43	9	0.00
18	12	9	0.00
18	49	9	0.00
18	37	9	0.00
18	38	9	0.00
18	48	9	0.00
18	36	9	0.00
18	7	9	0.00
18	21	5	0.00
18	6	5	0.00
18	1	5	0.00
18	22	5	0.00
18	24	3	0.00
18	23	3	0.00
18	10	2	5400.00
18	11	1	12600.00
19	17	9	0.00
19	27	9	0.00
19	20	9	0.00
19	14	9	0.00
19	2	9	0.00
19	1	9	0.00
19	47	9	0.00
19	4	9	0.00
19	10	5	0.00
19	8	5	0.00
19	18	5	0.00
19	29	5	0.00
19	36	3	0.00
19	33	3	0.00
19	42	2	5700.00
19	11	1	13300.00
20	24	9	0.00
20	14	9	0.00
20	43	9	0.00
20	36	9	0.00
20	3	9	0.00
20	47	9	0.00
20	42	9	0.00
20	2	9	0.00
20	45	5	0.00
20	33	5	0.00
20	4	5	0.00
20	27	5	0.00
20	11	3	0.00
20	9	3	0.00
20	31	2	6000.00
20	8	1	14000.00
\.


--
-- Data for Name: player; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.player (player_id, nickname, country_code, registered_date, clan) FROM stdin;
1	Raven1	RU	2024-01-22	FOX
2	Nova1	BR	2024-04-18	\N
3	Pike1	BR	2024-05-13	OWL
4	Wolf1	RU	2024-05-07	SUN
5	Bolt1	RU	2024-03-08	\N
6	Dusk1	RU	2024-10-12	SUN
7	Fox1	BR	2024-05-13	FOX
8	North1	FR	2024-04-13	FOX
9	Rust1	RU	2024-06-01	\N
10	Flint1	FR	2024-08-20	SUN
11	Raven2	BR	2024-04-01	\N
12	Nova2	RU	2024-07-12	OWL
13	Pike2	FR	2024-09-19	SUN
14	Wolf2	RU	2024-09-04	SUN
15	Bolt2	FR	2024-06-21	SUN
16	Dusk2	RU	2024-04-27	OWL
17	Fox2	RU	2024-03-06	\N
18	North2	RU	2024-02-03	FOX
19	Rust2	PL	2024-05-12	SUN
20	Flint2	DE	2024-09-07	\N
21	Raven3	RU	2024-04-03	FOX
22	Nova3	RU	2024-09-02	\N
23	Pike3	DE	2024-03-11	SUN
24	Wolf3	DE	2024-01-23	OWL
25	Bolt3	BR	2024-01-30	FOX
26	Dusk3	FR	2024-05-25	OWL
27	Fox3	FR	2024-05-25	\N
28	North3	PL	2024-09-05	\N
29	Rust3	PL	2024-08-25	\N
30	Flint3	PL	2024-02-05	OWL
31	Raven4	PL	2024-10-02	\N
32	Nova4	RU	2024-10-12	OWL
33	Pike4	RU	2024-03-16	FOX
34	Wolf4	RU	2024-05-10	SUN
35	Bolt4	BR	2024-02-13	\N
36	Dusk4	DE	2024-04-22	SUN
37	Fox4	BR	2024-04-03	FOX
38	North4	RU	2024-05-18	FOX
39	Rust4	RU	2024-07-28	\N
40	Flint4	RU	2024-08-04	SUN
41	Raven5	DE	2024-07-19	\N
42	Nova5	RU	2024-05-09	OWL
43	Pike5	PL	2024-04-01	\N
44	Wolf5	DE	2024-03-14	\N
45	Bolt5	FR	2024-09-27	OWL
46	Dusk5	RU	2024-02-27	SUN
47	Fox5	BR	2024-09-18	SUN
48	North5	FR	2024-09-10	\N
49	Rust5	RU	2024-01-25	FOX
50	Flint5	FR	2024-01-20	\N
\.


--
-- Data for Name: race; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.race (race_id, name) FROM stdin;
1	Space Marines
2	Chaos Space Marines
3	Orks
4	Eldar
5	Imperial Guard
6	Tau Empire
7	Necrons
8	Dark Eldar
9	Sisters of Battle
\.


--
-- Data for Name: series; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.series (series_id, tournament_id, player_a_id, player_b_id, round_no, slot_no, best_of) FROM stdin;
1	1	27	30	1	1	1
2	1	24	45	1	2	1
3	1	19	31	1	3	1
4	1	28	47	1	4	1
5	1	41	36	1	5	1
6	1	17	11	1	6	1
7	1	12	21	1	7	1
8	1	7	4	1	8	1
9	1	30	45	2	1	3
10	1	19	47	2	2	3
11	1	41	11	2	3	3
12	1	21	4	2	4	3
13	1	30	19	3	1	3
14	1	41	4	3	2	3
15	1	19	41	4	1	5
16	2	11	32	1	1	1
17	2	5	8	1	2	1
18	2	41	44	1	3	1
19	2	35	39	1	4	1
20	2	3	33	1	5	1
21	2	23	22	1	6	1
22	2	4	24	1	7	1
23	2	17	21	1	8	1
24	2	11	5	2	1	3
25	2	41	39	2	2	3
26	2	33	23	2	3	3
27	2	4	21	2	4	3
28	2	5	39	3	1	3
29	2	33	21	3	2	3
30	2	39	33	4	1	5
31	3	37	30	1	1	1
32	3	39	38	1	2	1
33	3	5	2	1	3	1
34	3	16	45	1	4	1
35	3	27	23	1	5	1
36	3	36	19	1	6	1
37	3	9	13	1	7	1
38	3	6	22	1	8	1
39	3	30	39	2	1	3
40	3	2	16	2	2	3
41	3	27	36	2	3	3
42	3	13	6	2	4	3
43	3	30	2	3	1	3
44	3	27	13	3	2	3
45	3	30	27	4	1	5
46	4	25	49	1	1	1
47	4	22	12	1	2	1
48	4	26	43	1	3	1
49	4	28	46	1	4	1
50	4	24	47	1	5	1
51	4	10	30	1	6	1
52	4	17	40	1	7	1
53	4	32	2	1	8	1
54	4	25	12	2	1	3
55	4	43	46	2	2	3
56	4	47	10	2	3	3
57	4	40	32	2	4	3
58	4	12	46	3	1	3
59	4	47	32	3	2	3
60	4	12	32	4	1	5
61	5	48	40	1	1	1
62	5	12	41	1	2	1
63	5	8	20	1	3	1
64	5	33	38	1	4	1
65	5	31	24	1	5	1
66	5	22	7	1	6	1
67	5	30	14	1	7	1
68	5	29	5	1	8	1
69	5	48	41	2	1	3
70	5	8	38	2	2	3
71	5	24	22	2	3	3
72	5	30	29	2	4	3
73	5	41	38	3	1	3
74	5	22	29	3	2	3
75	5	41	22	4	1	5
76	6	42	45	1	1	1
77	6	21	43	1	2	1
78	6	25	34	1	3	1
79	6	11	7	1	4	1
80	6	31	19	1	5	1
81	6	9	46	1	6	1
82	6	12	2	1	7	1
83	6	18	17	1	8	1
84	6	42	21	2	1	3
85	6	34	11	2	2	3
86	6	19	46	2	3	3
87	6	2	18	2	4	3
88	6	42	34	3	1	3
89	6	46	2	3	2	3
90	6	34	2	4	1	5
91	7	21	2	1	1	1
92	7	49	17	1	2	1
93	7	35	13	1	3	1
94	7	39	48	1	4	1
95	7	18	16	1	5	1
96	7	40	43	1	6	1
97	7	20	37	1	7	1
98	7	22	28	1	8	1
99	7	21	17	2	1	3
100	7	13	48	2	2	3
101	7	18	43	2	3	3
102	7	20	28	2	4	3
103	7	17	13	3	1	3
104	7	43	20	3	2	3
105	7	17	20	4	1	5
106	8	39	38	1	1	1
107	8	16	25	1	2	1
108	8	35	34	1	3	1
109	8	5	36	1	4	1
110	8	8	42	1	5	1
111	8	44	1	1	6	1
112	8	28	13	1	7	1
113	8	12	48	1	8	1
114	8	38	16	2	1	3
115	8	35	5	2	2	3
116	8	8	1	2	3	3
117	8	13	48	2	4	3
118	8	16	5	3	1	3
119	8	8	13	3	2	3
120	8	5	8	4	1	5
121	9	34	46	1	1	1
122	9	19	22	1	2	1
123	9	17	23	1	3	1
124	9	49	47	1	4	1
125	9	39	12	1	5	1
126	9	35	27	1	6	1
127	9	38	31	1	7	1
128	9	8	33	1	8	1
129	9	34	19	2	1	3
130	9	17	47	2	2	3
131	9	39	27	2	3	3
132	9	31	8	2	4	3
133	9	34	17	3	1	3
134	9	39	31	3	2	3
135	9	34	39	4	1	5
136	10	28	44	1	1	1
137	10	34	12	1	2	1
138	10	24	8	1	3	1
139	10	39	9	1	4	1
140	10	7	42	1	5	1
141	10	15	38	1	6	1
142	10	11	2	1	7	1
143	10	17	27	1	8	1
144	10	44	12	2	1	3
145	10	24	39	2	2	3
146	10	42	38	2	3	3
147	10	11	17	2	4	3
148	10	12	39	3	1	3
149	10	38	11	3	2	3
150	10	12	38	4	1	5
151	11	42	9	1	1	1
152	11	33	35	1	2	1
153	11	23	10	1	3	1
154	11	21	36	1	4	1
155	11	5	34	1	5	1
156	11	37	20	1	6	1
157	11	41	22	1	7	1
158	11	48	1	1	8	1
159	11	9	35	2	1	3
160	11	10	21	2	2	3
161	11	34	37	2	3	3
162	11	22	48	2	4	3
163	11	9	21	3	1	3
164	11	37	22	3	2	3
165	11	9	22	4	1	5
166	12	12	36	1	1	1
167	12	31	13	1	2	1
168	12	10	40	1	3	1
169	12	28	3	1	4	1
170	12	17	16	1	5	1
171	12	1	49	1	6	1
172	12	35	24	1	7	1
173	12	20	32	1	8	1
174	12	12	13	2	1	3
175	12	40	28	2	2	3
176	12	16	49	2	3	3
177	12	35	20	2	4	3
178	12	13	28	3	1	3
179	12	49	35	3	2	3
180	12	13	49	4	1	5
181	13	18	14	1	1	1
182	13	23	47	1	2	1
183	13	26	12	1	3	1
184	13	44	21	1	4	1
185	13	37	31	1	5	1
186	13	49	19	1	6	1
187	13	33	17	1	7	1
188	13	30	28	1	8	1
189	13	18	23	2	1	3
190	13	26	21	2	2	3
191	13	31	19	2	3	3
192	13	17	28	2	4	3
193	13	23	21	3	1	3
194	13	19	28	3	2	3
195	13	23	28	4	1	5
196	14	21	18	1	1	1
197	14	24	9	1	2	1
198	14	45	14	1	3	1
199	14	39	26	1	4	1
200	14	34	7	1	5	1
201	14	31	3	1	6	1
202	14	41	20	1	7	1
203	14	33	6	1	8	1
204	14	21	24	2	1	3
205	14	45	39	2	2	3
206	14	7	3	2	3	3
207	14	41	33	2	4	3
208	14	21	39	3	1	3
209	14	3	33	3	2	3
210	14	39	33	4	1	5
211	15	14	15	1	1	1
212	15	41	6	1	2	1
213	15	34	7	1	3	1
214	15	27	22	1	4	1
215	15	5	2	1	5	1
216	15	49	19	1	6	1
217	15	40	4	1	7	1
218	15	30	16	1	8	1
219	15	15	6	2	1	3
220	15	34	22	2	2	3
221	15	2	49	2	3	3
222	15	4	16	2	4	3
223	15	6	22	3	1	3
224	15	49	16	3	2	3
225	15	6	16	4	1	5
226	16	20	45	1	1	1
227	16	17	34	1	2	1
228	16	23	1	1	3	1
229	16	26	24	1	4	1
230	16	15	37	1	5	1
231	16	28	25	1	6	1
232	16	14	44	1	7	1
233	16	42	36	1	8	1
234	16	20	17	2	1	3
235	16	1	26	2	2	3
236	16	15	28	2	3	3
237	16	14	36	2	4	3
238	16	20	1	3	1	3
239	16	15	36	3	2	3
240	16	20	36	4	1	5
241	17	19	7	1	1	1
242	17	2	18	1	2	1
243	17	41	29	1	3	1
244	17	16	21	1	4	1
245	17	10	45	1	5	1
246	17	44	25	1	6	1
247	17	14	42	1	7	1
248	17	37	35	1	8	1
249	17	19	18	2	1	3
250	17	29	16	2	2	3
251	17	45	44	2	3	3
252	17	42	37	2	4	3
253	17	19	29	3	1	3
254	17	45	37	3	2	3
255	17	19	37	4	1	5
256	18	11	43	1	1	1
257	18	21	12	1	2	1
258	18	24	49	1	3	1
259	18	37	6	1	4	1
260	18	23	38	1	5	1
261	18	1	48	1	6	1
262	18	22	36	1	7	1
263	18	10	7	1	8	1
264	18	11	21	2	1	3
265	18	24	6	2	2	3
266	18	23	1	2	3	3
267	18	22	10	2	4	3
268	18	11	24	3	1	3
269	18	23	10	3	2	3
270	18	11	10	4	1	5
271	19	10	17	1	1	1
272	19	42	27	1	2	1
273	19	8	20	1	3	1
274	19	14	36	1	4	1
275	19	2	11	1	5	1
276	19	1	18	1	6	1
277	19	33	47	1	7	1
278	19	29	4	1	8	1
279	19	10	42	2	1	3
280	19	8	36	2	2	3
281	19	11	18	2	3	3
282	19	33	29	2	4	3
283	19	42	36	3	1	3
284	19	11	33	3	2	3
285	19	42	11	4	1	5
286	20	24	11	1	1	1
287	20	45	14	1	2	1
288	20	31	43	1	3	1
289	20	36	33	1	4	1
290	20	4	3	1	5	1
291	20	47	9	1	6	1
292	20	27	42	1	7	1
293	20	8	2	1	8	1
294	20	11	45	2	1	3
295	20	31	33	2	2	3
296	20	4	9	2	3	3
297	20	27	8	2	4	3
298	20	11	31	3	1	3
299	20	9	8	3	2	3
300	20	31	8	4	1	5
\.


--
-- Data for Name: tournament; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tournament (tournament_id, title, event_date, organizer, is_online) FROM stdin;
1	Sector Cup 1	2025-01-04	Arena	f
2	Sector Cup 2	2025-02-01	Sector	t
3	Sector Cup 3	2025-03-01	Orbit	t
4	Sector Cup 4	2025-03-29	Arena	t
5	Sector Cup 5	2025-04-26	Sector	f
6	Sector Cup 6	2025-05-24	Orbit	t
7	Sector Cup 7	2025-06-21	Arena	t
8	Sector Cup 8	2025-07-19	Sector	t
9	Sector Cup 9	2025-08-16	Orbit	f
10	Sector Cup 10	2025-09-13	Arena	t
11	Sector Cup 11	2025-10-11	Sector	t
12	Sector Cup 12	2025-11-08	Orbit	t
13	Sector Cup 13	2025-12-06	Arena	f
14	Sector Cup 14	2026-01-03	Sector	t
15	Sector Cup 15	2026-01-31	Orbit	t
16	Sector Cup 16	2026-02-28	Arena	t
17	Sector Cup 17	2026-03-28	Sector	f
18	Sector Cup 18	2026-04-25	Orbit	t
19	Sector Cup 19	2026-05-23	Arena	t
20	Sector Cup 20	2026-06-20	Sector	t
\.


--
-- Name: game_game_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.game_game_id_seq', 551, true);


--
-- Name: map_map_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.map_map_id_seq', 20, true);


--
-- Name: player_player_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.player_player_id_seq', 50, true);


--
-- Name: race_race_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.race_race_id_seq', 9, true);


--
-- Name: series_series_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.series_series_id_seq', 300, true);


--
-- Name: tournament_tournament_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tournament_tournament_id_seq', 20, true);


--
-- Name: game pk_game; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.game
    ADD CONSTRAINT pk_game PRIMARY KEY (game_id);


--
-- Name: map pk_map; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map
    ADD CONSTRAINT pk_map PRIMARY KEY (map_id);


--
-- Name: participant pk_participant; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.participant
    ADD CONSTRAINT pk_participant PRIMARY KEY (tournament_id, player_id);


--
-- Name: player pk_player; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player
    ADD CONSTRAINT pk_player PRIMARY KEY (player_id);


--
-- Name: race pk_race; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.race
    ADD CONSTRAINT pk_race PRIMARY KEY (race_id);


--
-- Name: series pk_series; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.series
    ADD CONSTRAINT pk_series PRIMARY KEY (series_id);


--
-- Name: tournament pk_tournament; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tournament
    ADD CONSTRAINT pk_tournament PRIMARY KEY (tournament_id);


--
-- Name: game uq_game_number; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.game
    ADD CONSTRAINT uq_game_number UNIQUE (series_id, game_no);


--
-- Name: map uq_map_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.map
    ADD CONSTRAINT uq_map_name UNIQUE (name);


--
-- Name: player uq_player_nickname; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.player
    ADD CONSTRAINT uq_player_nickname UNIQUE (nickname);


--
-- Name: race uq_race_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.race
    ADD CONSTRAINT uq_race_name UNIQUE (name);


--
-- Name: series uq_series_slot; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.series
    ADD CONSTRAINT uq_series_slot UNIQUE (tournament_id, round_no, slot_no);


--
-- Name: tournament uq_tournament_title; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tournament
    ADD CONSTRAINT uq_tournament_title UNIQUE (title);


--
-- Name: ix_game_duration; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_game_duration ON public.game USING btree (duration_sec DESC, game_id);


--
-- Name: ix_game_map; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_game_map ON public.game USING btree (map_id);


--
-- Name: ix_game_race_a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_game_race_a ON public.game USING btree (race_a_id);


--
-- Name: ix_game_race_b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_game_race_b ON public.game USING btree (race_b_id);


--
-- Name: ix_participant_player; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_participant_player ON public.participant USING btree (player_id);


--
-- Name: ix_series_a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_series_a ON public.series USING btree (tournament_id, player_a_id);


--
-- Name: ix_series_b; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_series_b ON public.series USING btree (tournament_id, player_b_id);


--
-- Name: game fk_game_map; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.game
    ADD CONSTRAINT fk_game_map FOREIGN KEY (map_id) REFERENCES public.map(map_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: game fk_game_race_a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.game
    ADD CONSTRAINT fk_game_race_a FOREIGN KEY (race_a_id) REFERENCES public.race(race_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: game fk_game_race_b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.game
    ADD CONSTRAINT fk_game_race_b FOREIGN KEY (race_b_id) REFERENCES public.race(race_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: game fk_game_series; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.game
    ADD CONSTRAINT fk_game_series FOREIGN KEY (series_id) REFERENCES public.series(series_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: participant fk_participant_player; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.participant
    ADD CONSTRAINT fk_participant_player FOREIGN KEY (player_id) REFERENCES public.player(player_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: participant fk_participant_tournament; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.participant
    ADD CONSTRAINT fk_participant_tournament FOREIGN KEY (tournament_id) REFERENCES public.tournament(tournament_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: series fk_series_a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.series
    ADD CONSTRAINT fk_series_a FOREIGN KEY (tournament_id, player_a_id) REFERENCES public.participant(tournament_id, player_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: series fk_series_b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.series
    ADD CONSTRAINT fk_series_b FOREIGN KEY (tournament_id, player_b_id) REFERENCES public.participant(tournament_id, player_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict qzNhvVVAAKWbwsNFqU0FmexJihT4DOc2V7A9EgmhS5jJVnVf2XMl7RocFRwujUr

