# https://developer.android.com/studio/intro/update
# ~/.AndroidStudio3.3/config/options/updates.xml
IDE_FILES=android-studio-ide-182.5314842-linux.zip
SDK_FILES=\
	3534162-studio.sdk-patcher.zip \
	android_m2repository_r47.zip \
	build-tools_r25.0.3-linux.zip \
	google_m2repository_gms_v9_1_rc07_wear_2_0_1_rc3.zip \
	platform-25_r03.zip platform-tools_r25.0.5-linux.zip \
	sdk-tools-linux-3859397.zip \
	sources-25_r01.zip
GRADLE_FILES=gradle-3.3-all.zip

ifndef DESTDIR
DESTDIR=.
endif

Android: $(SDK_FILES) $(IDE_FILES) $(GRADLE_FILES)
	mkdir -p $(DESTDIR)/$@/Sdk/extras \
	    $(DESTDIR)/$@/Sdk/build-tools \
	    $(DESTDIR)/$@/Sdk/platforms/android-25
	cp package.xml $(DESTDIR)/$@/Sdk/platforms/android-25
	ln -s ../../extras/android/android-7.1.1/android.jar $(DESTDIR)/$@/Sdk/platforms/android-25
	ln -s ../../extras/android/android-7.1.1/build.prop $(DESTDIR)/$@/Sdk/platforms/android-25
	cp package.xml $(DESTDIR)/$@/Sdk/platforms/android-25
	unzip -d $(DESTDIR)/$@/Sdk sdk-tools-linux-3859397.zip
	unzip -d $(DESTDIR)/$@/Sdk platform-tools_r25.0.5-linux.zip
	unzip -d $(DESTDIR)/$@/Sdk/patcher 3534162-studio.sdk-patcher.zip && \
	    mv $(DESTDIR)/$@/Sdk/patcher/sdk-patcher $(DESTDIR)/$@/Sdk/patcher/v4
	unzip -d $(DESTDIR)/$@/Sdk build-tools_r25.0.3-linux.zip && \
	    mv $(DESTDIR)/$@/Sdk/android-7.1.1 $(DESTDIR)/$@/Sdk/build-tools/25.0.3
	unzip -d $(DESTDIR)/$@/Sdk/extras/google google_m2repository_gms_v9_1_rc07_wear_2_0_1_rc3.zip
	unzip -d $(DESTDIR)/$@/Sdk/extras/android android_m2repository_r47.zip
	unzip -d $(DESTDIR)/$@/Sdk/extras/android platform-25_r03.zip
	unzip -d $(DESTDIR)/$@/Sdk/sources sources-25_r01.zip && \
	    mv $(DESTDIR)/$@/Sdk/sources/src $(DESTDIR)/$@/Sdk/sources/android-25
	unzip -d $(DESTDIR)/$@ android-studio-ide-182.5314842-linux.zip
	unzip -d $(DESTDIR)/$@/android-studio/gradle gradle-3.3-all.zip
	rm -rf $(DESTDIR)/$@/android-studio/gradle/gradle-3.2

$(GRADLE_FILES):
	wget https://downloads.gradle.org/distributions/$@

$(IDE_FILES):
	wget https://dl.google.com/dl/android/studio/ide-zips/3.3.2.0/$@

$(SDK_FILES):
	wget https://dl.google.com/android/repository/$@


