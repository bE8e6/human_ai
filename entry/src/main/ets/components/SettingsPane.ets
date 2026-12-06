import { UiStyle } from '../common/UiStyle';
import { LoginDevice } from '../common/Api';

@Component
export struct SettingsPane {
  @Prop embedded: boolean = false;
  @Prop myName: string = '';
  @Prop busy: boolean = false;
  @Prop devices: LoginDevice[] = [];
  @Link currentPassword: string;
  @Link newPassword: string;
  @Link nickname: string;
  @Link bio: string;
  @Link aiStyle: string;
  @Link aiTopics: string;
  @Link acceptingChoice: boolean;
  @Link busyChoice: boolean;
  @Link maxChats: string;
  @Link notificationEnabled: boolean;
  @Link notificationPreview: boolean;
  @Link emailInput: string;
  @Link emailCode: string;
  @Prop boundEmail: string = '';
  @Prop emailVerified: boolean = false;
  @Prop emailRequested: boolean = false;
  @Prop emailExpiresAt: number = 0;
  @Prop mailAvailable: boolean = false;
  @Prop capabilitiesKnown: boolean = false;
  @Prop activeChats: number = 0;
  @Prop profileDirty: boolean = false;
  @Prop availabilityDirty: boolean = false;
  @Prop preferencesDirty: boolean = false;
  onBack: () => void = () => {};
  onLogout: () => void = () => {};
  onPassword: () => void = () => {};
  onDevices: () => void = () => {};
  onRevoke: (sessionId: string) => void = () => {};
  onRevokeOthers: () => void = () => {};
  onProfile: () => void = () => {};
  onAvailability: () => void = () => {};
  onPreferences: () => void = () => {};
  onProfileDirty: () => void = () => {};
  onAvailabilityDirty: () => void = () => {};
  onPreferencesDirty: () => void = () => {};
  onEmailRequest: () => void = () => {};
  onEmailVerify: () => void = () => {};
  onEmailUnbind: () => void = () => {};
  onManage: (kind:string) => void = () => {};
  onPolicy: (kind:string) => void = () => {};
  onDelete: () => void = () => {};
  @State section: string = 'profile';
  @State contentInset: number = UiStyle.pageInset;
  private profileCanSave(): boolean { return !this.busy && this.profileDirty && this.nickname.trim().length > 0; }

  @Styles
  card() {
    .width('100%').padding(24).borderRadius(UiStyle.cardRadius).backgroundColor($r('app.color.surface')).shadow(UiStyle.cardElevation)
  }

  @Builder
  sectionTab(label: string, value: string) {
    Button(label, { type: ButtonType.Normal }).layoutWeight(1).height(UiStyle.controlHeight)
      .border({ width: { left: value === 'profile' ? 0 : 1 }, color: $r('app.color.border') })
      .borderRadius(value === 'profile' ? { topLeft: 24, bottomLeft: 24, topRight: 0, bottomRight: 0 } :
      value === 'security' ? { topLeft: 0, bottomLeft: 0, topRight: 24, bottomRight: 24 } : 0).fontSize(14)
      .fontWeight(this.section === value ? FontWeight.Bold : FontWeight.Medium)
      .backgroundColor(this.section === value ? $r('app.color.bubble_self') : Color.Transparent)
      .fontColor(this.section === value ? $r('app.color.accent') : $r('app.color.text_secondary'))
      .accessibilityText(label + (this.section === value ? '，已选中' : ''))
      .onClick(() => { this.section = value; })
  }

  @Builder
  label(value: string) {
    Text(value).fontSize(14).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
  }

  @Builder
  profileSection() {
    Column({ space: 12 }) {
      Text('个人资料').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))

      this.label('昵称')
      TextInput({ text: this.nickname, placeholder: '最多30字' }).maxLength(30).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
        .onChange((value: string) => { this.nickname = value; this.onProfileDirty(); }).accessibilityText('昵称')
      this.label('个人简介')
      TextArea({ text: this.bio, placeholder: '简介' }).maxLength(300).height(90).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
        .onChange((value: string) => { this.bio = value; this.onProfileDirty(); }).accessibilityText('个人简介')
      this.label('聊天风格')
      TextArea({ text: this.aiStyle, placeholder: '回复风格' }).maxLength(120).height(80).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
        .onChange((value: string) => { this.aiStyle = value; this.onProfileDirty(); }).accessibilityText('AI聊天风格')
      this.label('擅长话题')
      TextInput({ text: this.aiTopics, placeholder: '擅长话题' }).maxLength(200).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
        .onChange((value: string) => { this.aiTopics = value; this.onProfileDirty(); }).accessibilityText('AI擅长话题')
      Button('保存资料').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(15)
        .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
        .enabled(this.profileCanSave()).opacity(this.profileCanSave() ? 1 : 0.38).onClick(() => { this.onProfile(); })
    }.card().alignItems(HorizontalAlign.Start)
  }

  @Builder
  preferencesSection() {
    Column({ space: 16 }) {
      Column({ space: 16 }) {
        Row() {
          Text('接聊设置').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary')).layoutWeight(1)
          Text(this.activeChats + ' / ' + this.maxChats).fontSize(13).fontColor($r('app.color.accent'))
        }.width('100%')
        Row() {
          Text('开放接聊').fontColor($r('app.color.text_primary')).layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.acceptingChoice }).selectedColor($r('app.color.accent')).enabled(!this.busy)
            .onChange((value: boolean) => { this.acceptingChoice = value; this.onAvailabilityDirty(); }).accessibilityText('开放接聊')
        }.width('100%')
        Row() {
          Text('当前忙碌').fontColor($r('app.color.text_primary')).layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.busyChoice }).selectedColor($r('app.color.accent')).enabled(!this.busy)
            .onChange((value: boolean) => { this.busyChoice = value; this.onAvailabilityDirty(); }).accessibilityText('忙碌状态')
        }.width('100%')
        this.label('接聊上限')
        TextInput({ text: this.maxChats, placeholder: '1–100' }).type(InputType.Number).maxLength(3).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
          .onChange((value: string) => { this.maxChats = value; this.onAvailabilityDirty(); }).accessibilityText('接聊数量上限')

        Button('保存接聊').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(15)
          .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
          .enabled(!this.busy && this.availabilityDirty).opacity(!this.busy && this.availabilityDirty ? 1 : 0.38).onClick(() => { this.onAvailability(); })
      }.card().alignItems(HorizontalAlign.Start)
      Column({ space: 16 }) {
        Text('消息与提醒').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Row() {
          Text('聊天提醒').fontColor($r('app.color.text_primary')).layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.notificationEnabled }).selectedColor($r('app.color.accent')).enabled(!this.busy)
            .onChange((value: boolean) => { this.notificationEnabled = value; this.onPreferencesDirty(); }).accessibilityText('聊天通知开关')
        }.width('100%')
        Row() {
          Text('消息预览').fontColor($r('app.color.text_primary')).layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.notificationPreview }).selectedColor($r('app.color.accent')).enabled(!this.busy)
            .onChange((value: boolean) => { this.notificationPreview = value; this.onPreferencesDirty(); }).accessibilityText('通知预览')
        }.width('100%')

        Button('保存提醒').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(15)
          .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
          .enabled(!this.busy && this.preferencesDirty).opacity(!this.busy && this.preferencesDirty ? 1 : 0.38).onClick(() => { this.onPreferences(); })
      }.card().alignItems(HorizontalAlign.Start)
      Column({ space: 8 }) {
        Text('问题与安全').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary')).margin({ bottom: 4 })
        Button('黑名单').width('100%').height(UiStyle.controlHeight).borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.background')).fontColor($r('app.color.text_primary')).onClick(() => { this.onManage('blocks'); })
        Button('我的举报').width('100%').height(UiStyle.controlHeight).borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.background')).fontColor($r('app.color.text_primary')).onClick(() => { this.onManage('reports'); })
        Button('服务提醒').width('100%').height(UiStyle.controlHeight).borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.background')).fontColor($r('app.color.text_primary')).onClick(() => { this.onManage('notices'); })
      }.card().alignItems(HorizontalAlign.Start)
    }.width('100%')
  }

  @Builder
  securitySection() {
    Column({ space: 16 }) {
      Column({ space: 12 }) {
        Text('身份验证').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))

        this.label('当前密码')
        TextInput({ text: this.currentPassword, placeholder: '当前密码' }).type(InputType.Password).maxLength(128).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
          .onChange((value: string) => { this.currentPassword = value; }).accessibilityText('确认当前密码')
      }.card().alignItems(HorizontalAlign.Start)
      Column({ space: 12 }) {
        Text('修改密码').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        this.label('新密码')
        TextInput({ text: this.newPassword, placeholder: '8–128位' }).type(InputType.Password).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(128)
          .onChange((value: string) => { this.newPassword = value; }).accessibilityText('新密码')
        Button('修改密码').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
          .enabled(!this.busy && this.currentPassword.length > 0 && this.newPassword.length >= 8).onClick(() => { this.onPassword(); })
      }.card().alignItems(HorizontalAlign.Start)
      Column({ space: 12 }) {
        Text('绑定邮箱').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Text(this.boundEmail ? (this.boundEmail + (this.emailVerified ? ' · 已验证' : ' · 未验证')) : '未绑定')
          .fontSize(14).fontColor($r('app.color.text_secondary'))
        if (!this.mailAvailable) {
          Text(this.capabilitiesKnown ? '邮件未启用' : '连接中…')
            .fontSize(13).lineHeight(20).fontColor($r('app.color.text_secondary'))
        }
        this.label('邮箱地址')
        TextInput({ text: this.emailInput, placeholder: '邮箱地址' }).type(InputType.Email).maxLength(254).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
          .onChange((value: string) => { this.emailInput = value; }).accessibilityText('邮箱地址')
        Button(this.emailRequested ? '重新发送' : '发送验证码').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.bubble_self')).fontColor($r('app.color.accent'))
          .enabled(!this.busy && this.mailAvailable && this.emailInput.includes('@') && this.currentPassword.length >= 8)
          .onClick(() => { this.onEmailRequest(); })
        if (this.emailRequested) {
          Text('有效至 ' + new Date(this.emailExpiresAt).toLocaleTimeString()).fontSize(12).fontColor($r('app.color.text_secondary'))
          this.label('邮箱验证码')
          TextInput({ text: this.emailCode, placeholder: '验证码' }).type(InputType.Number).height(UiStyle.fieldHeight).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(6)
            .onChange((value: string) => { this.emailCode = value; }).accessibilityText('邮箱验证码')
          Button('绑定邮箱').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(14)
            .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
            .enabled(!this.busy && /^\d{6}$/.test(this.emailCode)).onClick(() => { this.onEmailVerify(); })
        }
        if (this.boundEmail) {
          Button('解绑邮箱').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor($r('app.color.danger_soft')).fontColor($r('app.color.error'))
            .enabled(!this.busy && this.currentPassword.length >= 8).onClick(() => { this.onEmailUnbind(); })
        }
      }.card().alignItems(HorizontalAlign.Start)
      Column({ space: 12 }) {
        Row() {
          Text('登录设备').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary')).layoutWeight(1)
          Button('刷新').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent'))
            .enabled(!this.busy).onClick(() => { this.onDevices(); })
        }.width('100%')
        ForEach(this.devices, (device: LoginDevice) => {
          Column({ space: 8 }) {
            Text(device.name + (device.current ? ' · 当前设备' : '')).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
            Text('最近使用：' + new Date(device.lastSeen).toLocaleString()).fontSize(12).fontColor($r('app.color.text_secondary'))
            Text('到期时间：' + new Date(device.expiresAt).toLocaleString()).fontSize(12).fontColor($r('app.color.text_secondary'))
            if (!device.current) {
              Button('退出此设备').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor($r('app.color.danger_soft')).fontColor($r('app.color.error'))
                .enabled(!this.busy).onClick(() => { this.onRevoke(device.id); })
            }
          }.padding(12).width('100%').alignItems(HorizontalAlign.Start).backgroundColor($r('app.color.background')).borderRadius(24)
        }, (device: LoginDevice) => device.id)
        Button('退出其他').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.bubble_self')).fontColor($r('app.color.accent'))
          .enabled(!this.busy).onClick(() => { this.onRevokeOthers(); })
      }.card().alignItems(HorizontalAlign.Start)
      Column({ space: 12 }) {
        Text('账号操作').fontSize(20).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
        Button('退出账号').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.bubble_self')).fontColor($r('app.color.accent')).onClick(() => { this.onLogout(); })

        Divider().color($r('app.color.border')).margin({ top: 4, bottom: 4 })
        Button('注销账号').height(UiStyle.controlHeight).width('100%').borderRadius(24).fontSize(14)
          .backgroundColor($r('app.color.danger_soft')).fontColor($r('app.color.error'))
          .enabled(!this.busy && this.currentPassword.length >= 8).onClick(() => { this.onDelete(); })

      }.card().alignItems(HorizontalAlign.Start)
    }.width('100%')
  }

  build() {
    Column({ space: 12 }) {
      if (!this.embedded) {
      Row({ space: 12 }) {
        Button('返回').height(UiStyle.controlHeight).borderRadius(24).fontSize(15).backgroundColor(Color.Transparent).fontColor($r('app.color.accent'))
          .accessibilityText('返回大厅').onClick(() => { this.onBack(); })
        Text('个人设置').fontSize(22).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).layoutWeight(1)
      }.width('100%').padding({ left: 8, right: 16, top: 8, bottom: 8 }).backgroundColor($r('app.color.surface'))
      }
      Row({ space: 12 }) {
        Text((this.nickname || this.myName).substring(0, 1).toUpperCase()).width(48).height(UiStyle.controlHeight).textAlign(TextAlign.Center)
          .fontSize(22).fontWeight(FontWeight.Medium).fontColor($r('app.color.accent')).backgroundColor($r('app.color.bubble_self')).borderRadius(24)
        Column({ space: 4 }) {
          Text(this.nickname || this.myName).fontSize(18).fontWeight(FontWeight.Bold).fontColor($r('app.color.text_primary'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          Text('@' + this.myName).fontSize(12).fontColor($r('app.color.text_secondary'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      }.padding(16).width('100%').backgroundColor($r('app.color.surface')).borderRadius(UiStyle.cardRadius).shadow(UiStyle.cardElevation)
      Row({ space: 0 }) {
        this.sectionTab('资料', 'profile')
        this.sectionTab('偏好', 'preferences')
        this.sectionTab('安全', 'security')
      }.width('100%').border({ width: 1, color: $r('app.color.border') }).borderRadius(24)
      Scroll() {
        Column({ space: 16 }) {
          if (this.section === 'profile') {
            this.profileSection()
          } else if (this.section === 'preferences') {
            this.preferencesSection()
          } else {
            this.securitySection()
          }
          Row({ space: 8 }) {
            Button('隐私政策').height(UiStyle.controlHeight).fontSize(12).borderRadius(24).backgroundColor(Color.Transparent).fontColor($r('app.color.text_secondary'))
              .onClick(() => { this.onPolicy('privacy'); })
            Button('使用规则').height(UiStyle.controlHeight).fontSize(12).borderRadius(24).backgroundColor(Color.Transparent).fontColor($r('app.color.text_secondary'))
              .onClick(() => { this.onPolicy('rules'); })
          }.width('100%').justifyContent(FlexAlign.Center)

        }.width('100%').padding({ bottom: 24 })
      }.layoutWeight(1).width('100%').scrollBar(BarState.Off)
    }.height('100%').width('100%').padding({ left: this.contentInset, right: this.contentInset }).backgroundColor($r('app.color.background'))
      .onAreaChange((_previous: Area, current: Area) => { this.contentInset = Number(current.width) >= 600 ? UiStyle.wideInset : UiStyle.pageInset; })
  }
}
