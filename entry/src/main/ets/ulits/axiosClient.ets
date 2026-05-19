//axiosClient.ets
import {
  AxiosError,
  AxiosHeaders,
  AxiosHttpRequest,
  AxiosRequestHeaders,
  AxiosResponse,
  FileUploadConfig,
  HttpPromise,
  UploadFile
} from '@nutpi/axios';
import { Log } from './logutil';
import { promptAction, router } from '@kit.ArkUI';

function showToast(msg: string) {
  Log.debug(msg)
  promptAction.showToast({ message: msg })
}

function showLoadingDialog(msg: string) {
  Log.debug(msg)
  // promptAction.showToast({ message: msg })
}

function hideLoadingDialog() {

}

// 移除硬编码的token，改为动态获取
// AppStorage.SetOrCreate('Authorization', "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6Miwibmlja25hbWUiOm51bGwsImF2YXRhciI6bnVsbCwiaWF0IjoxNzU0NjY2ODk3LCJleHAiOjE3NTQ3NTMyOTd9.32Kp1pCt-HIqKglOpLrRhOMdSjyonutEDkifQRaoZCo");

// 图片地址的前缀
//export const IMAGE_BASE_URL = 'https://source.felin.maotuai.com' // 正式环境
// export const IMAGE_BASE_URL = 'https://source.felintest.maotuai.com'   // 测试环境

// 通用响应数据结构（兼容 code 与 success 协议）
interface CommonResponse {
  code?: number;
  success?: boolean;
  message?: string;
}

/**
 * axios请求客户端创建
 */
const axiosClient = new AxiosHttpRequest({
  baseURL: "http://120.27.146.247:8000/api/v1", //正式环境
  // baseURL: "http://xqytest.maotuai.com/api",  //测试环境
  timeout: 10 * 1000,
  checkResultCode: false,
  showLoading: true,
  headers: new AxiosHeaders({
    'Content-Type': 'application/json'
  }) as AxiosRequestHeaders,
  interceptorHooks: {
    requestInterceptor: async (config) => {
      // 在发送请求之前做一些处理，例如打印请求信息
      // console.log('>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>')
      console.log('🌏网络请求Request 请求方法:', `${config.method}`);
      console.log('🌏网络请求Request 请求链接:', `${config.baseURL}${config.url}`);
      console.log('🌏网络请求Request Params:', `${JSON.stringify(config.params)}`);
      console.log('🌏网络请求Request Data:', `${JSON.stringify(config.data)}`);
      // console.log('<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<')

      // 动态获取token
      //const token = AppAuthManager.getToken();
      // if (token && config.headers) {
      //   config.headers['Authorization'] = 'Bearer ' + token;
      //   // console.log('token','Bearer ' + token)
      // }

      // 添加设备ID到请求头，用于多点登录和安全机制辅助校验
      if (config.headers) {
        try {
          //const deviceId = await DeviceManager.getDeviceId();
          //config.headers['uid'] = deviceId;
          // console.log('🔧 [登录系统] 网络请求添加设备ID (uid):', deviceId);
          //Log.debug('网络请求添加设备ID:', deviceId);
        } catch (error) {
          console.error('❌ [登录系统] 获取设备ID失败:', JSON.stringify(error));
          Log.error('获取设备ID失败:', JSON.stringify(error));
        }
      }

      axiosClient.config.showLoading = config.showLoading
      if (config.showLoading) {
        showLoadingDialog("加载中...")
      }
      if (config.checkLoginState) {
        // 检查登录状态
        // if (!AppAuthManager.getToken())
        // {
        //   if (config.needJumpToLogin) {
        //     // 可以在这里跳转到登录页面
        //     // router.replaceUrl({ url: 'pages/LoginPage' });
        //   }
        //   throw new Error("请登录")
        // }
      }

      return config;
    },
    requestInterceptorCatch: (err:Error) => {
      console.error("网络请求RequestError", err.toString())
      if (axiosClient.config.showLoading) {
        hideLoadingDialog()
      }
      return err;
    },
    responseInterceptor: (response:AxiosResponse<CommonResponse>) => {
      // 优先执行自己的请求响应拦截器，再执行通用请求的
      if (axiosClient.config.showLoading) {
        hideLoadingDialog()
      }
      console.log('🌏网络请求response:', `${JSON.stringify(response)}`);
      console.log('🌏网络请求response Data:', `${JSON.stringify(response.data)}`);
      if (response.status === 200) {
        const data: CommonResponse = response.data as CommonResponse;
        const ok = (data.code === 0 || data.success === true);
        if (!ok) {
          errorHandle(response);
          return Promise.reject(response);
        }
        return Promise.resolve(response);
      }
      return Promise.reject(response);
    },
    responseInterceptorCatch: (error:Error) => {
      if (axiosClient.config.showLoading) {
        hideLoadingDialog()
      }
      console.error("网络请求响应异常", error.toString());
      errorHandler(error);
      return Promise.reject(error);
    },
  }
});

// 处理业务错误
async function errorHandle(response:AxiosResponse<CommonResponse>) {
  const data: CommonResponse = response.data as CommonResponse;
  switch (data.code) {
    case 401:
      await handle401Error();
      break;
    // 403 token过期
    // 登录过期对用户进行提示
    // 清除本地token和清空vuex中token对象
    // 跳转登录页面
    case 403:
      showToast("登录过期，请重新登录")
      handleLogout();
      break;
    // 404请求不存在
    case 404:
      showToast("网络请求不存在")
      break;
    default:
      const message: string = data.message ?? '';
      if (message && !message.includes('用户未加入任何家庭')) {
        showToast(message);
      }
      break
  }
}

// 处理401错误 - 尝试续票
async function handle401Error() {
  try {
    Log.info('检测到401错误，开始续票处理');
    // if (!renewalSuccess) {
    //   Log.warn('401错误续票失败，跳转到登录页面');
    //   await handleLogout();
    // } else {
    //   Log.info('401错误续票成功，用户可继续使用');
    // }
  } catch (error) {
    Log.error('处理401错误失败:', error);
    await handleLogout();
  }
}

// 统一的登出处理
async function handleLogout() {
  try {
    // 清除token
    // 跳转到登录页面
    router.replaceUrl({ url: 'pages/LoginPage' });
  } catch (error) {
    console.error('登出处理失败:', JSON.stringify(error));
    // 即使出错也要跳转到登录页面
    router.replaceUrl({ url: 'pages/LoginPage' });
  }
}

interface DataItem {
  message: string;
}
interface ErrorItem {
  status: number;
  data:DataItem;
}
interface CustomError extends Error {
  response?: ErrorItem;
}
async function errorHandler(error: Error) {
  if (error instanceof AxiosError) {
    //showToast(error.message)
  } else if (error != undefined ) {
    const err:CustomError = error as CustomError
    if(err.response != undefined && err.response.status){
      switch (err.response.status) {
        // 401: 未登录
        // 未登录则跳转登录页面，并携带当前页面的路径
        // 在登录成功后返回当前页面，这一步需要在登录页操作。
        case 401:
          await handle401Error();
          break;
        // 403 token过期
        // 登录过期对用户进行提示
        // 清除本地token和清空vuex中token对象
        // 跳转登录页面
        case 403:
          showToast("登录过期，请重新登录")
          handleLogout();
          break;
        // 404请求不存在
        case 404:
          showToast("网络请求不存在")
          break;

        // 其他错误，直接抛出错误提示
        default:
          if (err.response.data.message) {
            // 过滤掉不需要显示的提示信息
            const message:string = err.response.data.message;
            if (message && !message.includes('用户未加入任何家庭')) {
              showToast(message);
            }
          }
      }
    }
  }
}

// 导出AppAuthManager供其他模块使用
export { axiosClient, HttpPromise, UploadFile, FileUploadConfig };


