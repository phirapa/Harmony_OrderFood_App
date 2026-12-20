package com.seecen.backend_server.result;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 通用返回结果类
 * 作用：用于统一 API 响应格式
 * @param <T> ：响应的数据类型
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Result<T> {

    // 响应的状态码：2000 表示响应成功  4000 表示响应失败
    private int code;

    // 响应的信息
    private String message;

    // 响应数据, T 表示泛型
    private T data;

    /**
     * 无数据的成功响应
     * @param message
     * @return
     * @param <T>
     */
    public  static <T> Result<T> success(String message){
        return new Result<>(2000, message, null);
    }

    /**
     * 带数据的成功响应
     * @param message
     * @param data
     * @return
     * @param <T>
     */
    public  static <T> Result<T> success(String message, T data){
        return new Result<>(2000, message, data);
    }

    /**
     * 无数据的失败响应
     * @param message
     * @return
     * @param <T>
     */
    public  static <T> Result<T> error(String message){
        return new Result<>(4000, message, null);
    }

    /**
     * 有数据的失败响应
     * @param message
     * @param data
     * @return
     * @param <T>
     */
    public  static <T> Result<T> error(String message, T data){
        return new Result<>(4000, message, data);
    }
}
