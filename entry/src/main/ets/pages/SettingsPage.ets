import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_LG, F_SM, F_BODY, F_LG, APP_NAME, APP_VERSION } from '../common/Constants'
import router from '@ohos.router'
import { UserManager } from '../common/UserManager'

@Entry @Component struct SettingsPage {
  @State isDark: boolean = false

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text('设置').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      // Dark mode
      Row() {
        Text('深色模式').fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.isDark }).onChange((v: boolean) => { this.isDark = v })
      }.width('100%').padding(S_LG).backgroundColor(C_CARD).margin({ top: S_MD })

      // Menu items
      Column() {
        ForEach(['账号与安全', '隐私设置', '通知设置', '缓存管理', '帮助与反馈'], (item: string) => {
          Row() {
            Text(item).fontSize(F_BODY).fontColor(C_TEXT1).layoutWeight(1)
            Image($r('sys.symbol.chevron_right')).width(16).height(16).fillColor(C_TEXT3)
          }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD + 2, bottom: S_MD + 2 })
        }, (item: string) => item)
      }.width('100%').backgroundColor(C_CARD).margin({ top: S_MD })

      // About
      Column() {
        Text(APP_NAME + ' v' + APP_VERSION).fontSize(F_SM).fontColor(C_TEXT2)
        Text('Vibe your code, share your prompt').fontSize(F_SM).fontColor(C_TEXT3).margin({ top: 2 })
      }.width('100%').padding(S_XL).alignItems(HorizontalAlign.Center).margin({ top: 24 })

      Button('切换账号').fontSize(F_BODY).fontColor(C_PRIMARY).backgroundColor(C_CARD).borderRadius(22)
        .borderWidth(1).borderColor(C_PRIMARY).height(44).width('80%').margin({ top: S_LG })
        .onClick(() => {
          let mgr = UserManager.getInstance()
          mgr.switchAccount().then(() => { router.pushUrl({ url: 'pages/LoginPage' }) })
        })
      Button('退出登录').fontSize(F_BODY).fontColor(C_TEXT3).backgroundColor(C_BG).borderRadius(22)
        .height(44).width('80%').margin({ top: S_MD })
        .onClick(() => {
          let mgr = UserManager.getInstance()
          mgr.logout().then(() => { router.pushUrl({ url: 'pages/LoginPage' }) })
        })
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
