# The ads SDK brings old Room (2.2.5) and WorkManager (2.7.0). They create these classes by
# reflection, but their own rules keep only the class: from AGP 9 on R8 then drops the constructor,
# and the app crashes at start (Room) or background work fails (InputMerger).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
