import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_BORDER, C_DARK,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, F_CAPT, F_SM, F_BODY, F_LG, F_H1, APP_NAME } from '../common/Constants'
import { promptAction } from '@kit.ArkUI'
import router from '@ohos.router'
import { UserManager } from '../common/UserManager'
import { api } from '../common/ApiClient'

@Entry @Component struct LoginPage {
  @State phone: string = ''
  @State code: string = ''
  @State isRegister: boolean = false
  @State nickname: string = ''
  private userMgr: UserManager = UserManager.getInstance()

  aboutToAppear(): void {
    api.onMessage((type: string, data: Record<string, Object>) => {
      if (type === 'user:login_result' && data['user']) {
        let user = data['user'] as Record<string, Object>
        let name = user['displayName'] as string || '新用户'
        // Save to local UserManager
        this.userMgr.login(this.phone.trim(), name).then(() => {
          promptAction.showToast({ message: this.isRegister ? '注册成功！🐕' : '登录成功！🐕', duration: 1500 })
          setTimeout(() => { router.back() }, 600)
        })
      }
    })
  }

  login(): void {
    if (this.phone.trim().length < 11) {
      promptAction.showToast({ message: '请输入正确手机号', duration: 1500 })
      return
    }
    if (this.isRegister && !this.nickname.trim()) {
      promptAction.showToast({ message: '请输入昵称', duration: 1500 })
      return
    }
    let name = this.isRegister ? this.nickname.trim() : ''
    if (api.isConnected()) {
      api.login(this.phone.trim(), name)
    } else {
      // Offline: use local UserManager
      this.userMgr.login(this.phone.trim(), name).then(() => {
        promptAction.showToast({ message: this.isRegister ? '离线注册成功' : '离线登录成功', duration: 1500 })
        setTimeout(() => { router.back() }, 600)
      })
    }
  }

  build() {
    Column() {
      Column() {
        Text('🐕').fontSize(80)
        Text(APP_NAME).fontSize(F_H1).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold).margin({ top: S_MD })
        Text('AI创作者的Vibe社区').fontSize(F_BODY).fontColor(C_TEXT2).margin({ top: S_SM })
      }.width('100%').margin({ top: 60 })

      Column() {
        if (this.isRegister) {
          TextInput({ placeholder: '昵称（给自己取个名字）', text: this.nickname })
            .fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_CARD).borderRadius(R_MD)
            .borderWidth(1).borderColor(C_BORDER).height(50).padding({ left: S_LG }).width('100%')
            .onChange((v: string) => { this.nickname = v }).margin({ bottom: S_MD })
        }

        TextInput({ placeholder: '手机号（随便填11位）', text: this.phone })
          .fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_CARD).borderRadius(R_MD)
          .borderWidth(1).borderColor(C_BORDER).height(50).padding({ left: S_LG }).width('100%').type(InputType.PhoneNumber)
          .onChange((v: string) => { this.phone = v }).margin({ bottom: S_MD })

        Row() {
          TextInput({ placeholder: '验证码（随便填）', text: this.code })
            .fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_CARD).borderRadius(R_MD)
            .borderWidth(1).borderColor(C_BORDER).layoutWeight(1).height(50).padding({ left: S_LG }).type(InputType.Number)
            .onChange((v: string) => { this.code = v })
          Text('获取验证码').fontSize(F_SM).fontColor(C_PRIMARY).fontWeight(FontWeight.Medium).margin({ left: S_MD })
            .onClick(() => { promptAction.showToast({ message: '验证码已发送', duration: 1500 }) })
        }.width('100%').margin({ bottom: S_XL })

        Button(this.isRegister ? '注册加入 VBDog' : '登录').fontSize(F_LG).fontColor('#FFFFFF')
          .backgroundColor(C_PRIMARY).borderRadius(24).height(50).width('100%').fontWeight(FontWeight.Bold)
          .enabled(this.phone.length >= 11).onClick(() => { this.login() })
      }.width('100%').padding({ left: S_XL, right: S_XL, top: S_XL })

      Text(this.isRegister ? '已有账号？去登录' : '没有账号？去注册').fontSize(F_SM).fontColor(C_PRIMARY)
        .margin({ top: S_LG }).onClick(() => { this.isRegister = !this.isRegister })

      Text('模拟登录，任意手机号即可').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: S_XL })
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
