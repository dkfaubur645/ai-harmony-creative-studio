import { textToSpeech } from '@kit.CoreSpeechKit';

export interface SpeechSynthesisListener {
  onStart: () => void;
  onComplete: () => void;
  onStop: () => void;
  onError: (message: string) => void;
}

export class SpeechSynthesisService {
  private engine: textToSpeech.TextToSpeechEngine | null = null;
  private initializing: Promise<void> | null = null;

  private async ensureEngine(): Promise<void> {
    if (this.engine !== null) {
      return;
    }
    if (this.initializing !== null) {
      return this.initializing;
    }
    this.initializing = this.createEngine();
    try {
      await this.initializing;
    } finally {
      this.initializing = null;
    }
  }

  private async createEngine(): Promise<void> {
    this.engine = await textToSpeech.createEngine({
      language: 'zh-CN',
      person: 0,
      online: 1,
      extraParams: {
        'style': 'interaction-broadcast',
        'locate': 'CN',
        'name': 'AIHarmonyCreativeStudio'
      }
    });
  }

  async speak(text: string, listener: SpeechSynthesisListener): Promise<void> {
    const content: string = text.trim().slice(0, 10000);
    if (!content) {
      listener.onError('请输入需要朗读的文字');
      return;
    }
    try {
      await this.ensureEngine();
      if (this.engine === null) {
        listener.onError('语音引擎初始化失败');
        return;
      }
      if (this.engine.isBusy()) {
        this.engine.stop();
      }
      this.engine.setListener({
        onStart: () => listener.onStart(),
        onComplete: () => listener.onComplete(),
        onStop: () => listener.onStop(),
        onError: (_requestId: string, errorCode: number, errorMessage: string) => {
          listener.onError('语音合成失败（' + errorCode.toString() + '）：' + errorMessage);
        }
      });
      const extraParams: Record<string, Object> = {
        'queueMode': 0,
        'speed': 1,
        'volume': 2,
        'pitch': 1,
        'languageContext': 'zh-CN',
        'audioType': 'pcm',
        'soundChannel': 3,
        'playType': 1
      };
      this.engine.speak(content, {
        requestId: 'ai-harmony-' + Date.now().toString(),
        extraParams: extraParams
      });
    } catch (error) {
      listener.onError('当前设备暂时无法使用系统语音合成');
    }
  }

  stop(): void {
    if (this.engine !== null && this.engine.isBusy()) {
      this.engine.stop();
    }
  }

  release(): void {
    if (this.engine !== null) {
      if (this.engine.isBusy()) {
        this.engine.stop();
      }
      this.engine.shutdown();
      this.engine = null;
    }
  }
}
