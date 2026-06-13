package com.common.utils;

import com.alibaba.excel.EasyExcel;
import com.alibaba.excel.ExcelWriter;
import com.alibaba.excel.write.metadata.WriteSheet;
import com.alibaba.excel.write.style.column.LongestMatchColumnWidthStyleStrategy;

import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;

public class ExcelUtil {
    public static void writeExcel(String filename, HttpServletResponse response,  List<?> list, Class<?> headClazz) throws IOException {
        response.setContentType("application/vnd.ms-excel");
        response.setCharacterEncoding("utf-8");
        String fileName = URLEncoder.encode(filename, "UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename = " + fileName + ".xlsx");
        ExcelWriter excelWriter = EasyExcel.write(response.getOutputStream()).build();
        WriteSheet sheet = EasyExcel.writerSheet(0,"sheet")
                .registerWriteHandler(new LongestMatchColumnWidthStyleStrategy())  // 列宽自适应
                .head(headClazz).build();
        excelWriter.write(list, sheet);
        excelWriter.finish();
    }

    /**
     * 使用自定义表头和数据导出Excel
     * @param filename 文件名
     * @param response HttpServletResponse
     * @param headList 表头列表，每个元素是一个List<String>，如 [["序号"], ["项目名称"], ...]
     * @param dataList 数据列表，每个元素是一个List<Object>，与表头一一对应
     */
    public static void writeExcelWithHead(String filename, HttpServletResponse response,
                                          List<List<String>> headList, List<List<Object>> dataList) throws IOException {
        response.setContentType("application/vnd.ms-excel");
        response.setCharacterEncoding("utf-8");
        String fileName = URLEncoder.encode(filename, "UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename = " + fileName + ".xlsx");
        EasyExcel.write(response.getOutputStream())
                .head(headList)
                .registerWriteHandler(new LongestMatchColumnWidthStyleStrategy())
                .sheet("sheet")
                .doWrite(dataList);
    }
}
