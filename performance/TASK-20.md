# Task 20 — Developer A vs. Developer B

## 1. Same result?

- Rows returned by A: **15,044**
- Rows returned by B: **15,044**

## 2. Actual execution plans

![Developer A plan](screenshots/01-dev-a-actual-plan.png)

![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators (every operator: what it does, why SQL Server chose it)

| Operator | Explanation |
|---|---|
| Index Scan | بيقرأ بيانات من الـ Nonclustered Index على الجدول. |
| Stream Aggregate | بيجمع الصفوف المتكررة حسب المفتاح المستخدم، وبيقلل التكرار. |
| Parallelism (Repartition Streams) | بيوزّع الصفوف على أكتر من Thread علشان التنفيذ المتوازي. |
| Bitmap (Bitmap Create) | بيجهز Bitmap Filter لتقليل الصفوف غير المطابقة أثناء التنفيذ. |
| Hash Match (Right Semi Join) | بيستخدم Hash Matching علشان يحتفظ بالصفوف اللي ليها تطابق في الطرف الآخر. |
| Sort | بيرتب النتائج حسب StudentNumber ثم Id. |
| Parallelism (Gather Streams) | بيجمع النتائج من الـ Threads المختلفة في مسار واحد. |
| SELECT | بيرجع النتيجة النهائية للمستخدم. |

## 4. Duplicate enrollments (where each plan removes them)

**Developer A:**

استخدمنا `DISTINCT` لأن الـ `JOIN` ممكن يرجّع الطالب أكتر من مرة لو عنده أكتر من Enrollment.

SQL Server بيستخدم `Stream Aggregate` في الخطة لتجميع القيم المتكررة وإزالة التكرار.

**Developer B:**

استخدمنا `EXISTS` علشان نتحقق من وجود Enrollment واحد على الأقل للطالب، من غير ما نرجّع صف لكل Enrollment.

والـ Optimizer حول الاستعلام إلى `Semi Join`، وده بيضمن إن الطالب يظهر مرة واحدة.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)

| Operator | Where it appears |
|---|---|
| Index Scan | Enrollments and StudentProfiles |
| Sort | لترتيب النتائج |
| Stream Aggregate | لإزالة التكرار في خطة Developer A |

## 6. STATISTICS IO and TIME

![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)

![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

## 7. Five runs after warm-up

| Run | Execution Order | A elapsed (ms) | B elapsed (ms) |
|---|---|---:|---:|
| 1 | A → B | 0 | 0 |
| 2 | B → A | 0 | 0 |
| 3 | A → B | 0 | 0 |
| 4 | B → A | 0 | 0 |
| 5 | A → B | 0 | 0 |
| **Average** | — | **0** | **0** |

## 8. Comparison

| Metric | Developer A | Developer B |
|---|---:|---:|
| Returned rows | 15,044 | 15,044 |
| Logical reads | 4,311 | 4,311 |
| Physical reads | 3 | 3 |
| Average CPU time (ms) | — | — |
| Average elapsed time (ms) | 0 | 0 |
| Main logical operators | Right Semi Join | Right Semi Join |
| Main physical operators | Hash Match | Hash Match |
| Estimated subtree cost | 4.55967 | 4.55967 |
| Final conclusion | No measurable difference | No measurable difference |

## 9. Conclusion

الـ `EXISTS` بتعمل check إذا كان فيه على الأقل record واحد مرتبط بالـ student في جدول `Enrollments`، وبالتالي بترجع كل Student مرة واحدة من غير ما نحتاج نستخدم `DISTINCT`.

أما الـ `DISTINCT` فبتشيل الـ duplicate rows اللي ممكن تنتج من الـ `JOIN` لو الـ student عنده أكتر من enrollment.

كنت متوقعة إن Query الـ `EXISTS` تكون أسرع لأنها بتكتفي بالتحقق من وجود matching records، لكن لما قارنت الـ Execution Plans لقيت إنهم تقريبًا identical، واستخدموا نفس الـ main logical and physical operators (`Right Semi Join` و `Hash Match`). وبالتالي، الـ Performance Measurements كانت متساوية في الاختبارات بتاعتي، ومفيش measurable performance difference بين الـ two queries.

وممكن النتيجة تختلف لو حجم الـ data زاد أو الـ indexes اتغيرت، لأن SQL Server ممكن يختار Execution Plan مختلف حسب ظروف قاعدة البيانات.